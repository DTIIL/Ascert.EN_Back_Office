package com.ascerten.backofficeapplication.service;

import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.ascerten.backofficeapplication.dto.FactoryLotRow;
import com.ascerten.backofficeapplication.repository.FactoryUnitRepository;
import com.ascerten.backofficeapplication.repository.UserRepository;
import com.ascerten.backofficeapplication.util.FactorySerials;

@Service
public class FactoryLotService {

    public static final int LOT_SIZE = 10;
    public static final String VENDOR_CODE = "12";
    public static final int FIRST_BATCH = 101;
    public static final int MAX_BATCH = 999;

    private static final ZoneId INDIA = ZoneId.of("Asia/Kolkata");
    private static final DateTimeFormatter CREATED_FORMAT =
            DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a", Locale.ENGLISH);

    private final FactoryUnitRepository factoryUnitRepository;
    private final UserRepository userRepository;

    public FactoryLotService(
            FactoryUnitRepository factoryUnitRepository,
            UserRepository userRepository) {
        this.factoryUnitRepository = factoryUnitRepository;
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public String nextBatchId() {
        int next = Math.max(factoryUnitRepository.maxNumericBatchId(), FIRST_BATCH - 1) + 1;
        if (next > MAX_BATCH) {
            return null;
        }
        return String.format("%03d", next);
    }

    @Transactional(readOnly = true)
    public String latestBatchId() {
        return factoryUnitRepository.latestBatchId();
    }

    @Transactional(readOnly = true)
    public List<FactoryLotRow> getLot(String batchId) {
        if (batchId == null || !batchId.matches("[0-9]{3}")) {
            throw new IllegalArgumentException("Batch ID must be three digits");
        }
        List<FactoryLotRow> rows = factoryUnitRepository.findLot(batchId);
        if (rows.isEmpty()) {
            throw new IllegalArgumentException("Lot " + batchId + " was not found");
        }
        return rows;
    }

    @Transactional
    public List<FactoryLotRow> generateNextLot(Long createdBy) {
        factoryUnitRepository.lockLotGeneration();
        String batchId = nextBatchIdUnlocked();
        Long actorId = createdBy != null && userRepository.existsById(createdBy)
                ? createdBy
                : null;

        List<String> serials = new ArrayList<>(LOT_SIZE);
        for (int running = 1; running <= LOT_SIZE; running++) {
            String serial = FactorySerials.generate(batchId, VENDOR_CODE, running);
            if (!FactorySerials.isValid(serial, batchId)) {
                throw new IllegalStateException("Generated serial failed checksum validation");
            }
            if (factoryUnitRepository.serialExists(serial)) {
                throw new IllegalStateException("Serial number already exists: " + serial);
            }
            serials.add(serial);
        }

        try {
            for (String serial : serials) {
                factoryUnitRepository.insertExpected(actorId, batchId, serial);
            }
        } catch (jakarta.persistence.PersistenceException | org.springframework.dao.DataAccessException exception) {
            throw new IllegalStateException("Lot " + batchId + " could not be saved because a serial already exists");
        }

        List<FactoryLotRow> saved = factoryUnitRepository.findLot(batchId);
        if (saved.size() != LOT_SIZE) {
            throw new IllegalStateException("Lot " + batchId + " did not save 10 serials");
        }
        return saved;
    }

    public String toExcel(List<FactoryLotRow> rows) {
        StringBuilder xml = new StringBuilder();
        xml.append("<?xml version=\"1.0\"?>")
                .append("<Workbook xmlns=\"urn:schemas-microsoft-com:office:spreadsheet\" ")
                .append("xmlns:ss=\"urn:schemas-microsoft-com:office:spreadsheet\">")
                .append("<Worksheet ss:Name=\"Lot\"><Table>");
        appendRow(xml, List.of(
                "Serial Number",
                "Batch ID",
                "Vendor code",
                "Running number",
                "Check digit",
                "Status",
                "Created datetime"
        ));
        for (FactoryLotRow row : rows) {
            appendRow(xml, List.of(
                    nullToEmpty(row.serialNumber()),
                    nullToEmpty(row.batchId()),
                    nullToEmpty(row.vendorCode()),
                    nullToEmpty(row.runningNumber()),
                    nullToEmpty(row.checkDigit()),
                    nullToEmpty(row.status()),
                    formatCreated(row.createdDatetime())
            ));
        }
        xml.append("</Table></Worksheet></Workbook>");
        return xml.toString();
    }

    private String nextBatchIdUnlocked() {
        int next = Math.max(factoryUnitRepository.maxNumericBatchId(), FIRST_BATCH - 1) + 1;
        if (next > MAX_BATCH) {
            throw new IllegalStateException("No unused 3-digit batch ID remains");
        }
        return String.format("%03d", next);
    }

    private static void appendRow(StringBuilder xml, List<String> cells) {
        xml.append("<Row>");
        for (String cell : cells) {
            xml.append("<Cell><Data ss:Type=\"String\">")
                    .append(escapeXml(cell))
                    .append("</Data></Cell>");
        }
        xml.append("</Row>");
    }

    private static String formatCreated(OffsetDateTime value) {
        if (value == null) {
            return "";
        }
        return CREATED_FORMAT.format(value.atZoneSameInstant(INDIA));
    }

    private static String escapeXml(String value) {
        return nullToEmpty(value)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;");
    }

    private static String nullToEmpty(String value) {
        return value == null ? "" : value;
    }
}
