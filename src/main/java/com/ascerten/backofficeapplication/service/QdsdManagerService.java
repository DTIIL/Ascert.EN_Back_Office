package com.ascerten.backofficeapplication.service;


import com.ascerten.backofficeapplication.dto.QdsdManagerResponse;
import com.ascerten.backofficeapplication.dto.QdsdDetailsResponse;
import com.ascerten.backofficeapplication.dto.DownloadHistoryResponse;
import com.ascerten.backofficeapplication.dto.SigningHistoryResponse;
import com.ascerten.backofficeapplication.dto.ErrorLogResponse;
import com.ascerten.backofficeapplication.dto.ActivityHistoryResponse;
import com.ascerten.backofficeapplication.repository.QdsdManagerRepository;
import com.ascerten.backofficeapplication.util.PiiMasking;


import org.springframework.stereotype.Service;


import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;


@Service
public class QdsdManagerService {

    private final QdsdManagerRepository qdsdManagerRepository;

    private static final DateTimeFormatter DATE_FORMAT =
            DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a");


    public QdsdManagerService(QdsdManagerRepository qdsdManagerRepository) {
        this.qdsdManagerRepository = qdsdManagerRepository;
    }


    // Fetch QDSD Manager records
    public List<QdsdManagerResponse> getQdsdList() {

        List<Object[]> results = qdsdManagerRepository.getQdsdList();
        List<QdsdManagerResponse> qdsdList = new ArrayList<>();

        for (Object[] row : results) {

            Long id = toLong(row[0]);
            // UI "Serial Number" is qdsd_details.qdsd_id (not certificate serial).
            String qdsdId = toStringValue(row[1]);
            String assignedUser = toStringValue(row[2]);
            String organization = toStringValue(row[3]);
            String pairingStatus = toStringValue(row[4]);
            String downloadStatus = toStringValue(row[5]);
            String qdsdStatus = toStringValue(row[6]);

            // Both values are converted to India time in SQL, like the report pages.
            String lastUsed = toStringValue(row[7]);
            LocalDate lastUsedDate = toLocalDate(row[8]);

            QdsdManagerResponse response = new QdsdManagerResponse(
                    id,
                    qdsdId,
                    qdsdId,
                    PiiMasking.name(assignedUser),
                    organization,
                    pairingStatus,
                    downloadStatus,
                    qdsdStatus,
                    lastUsed
            );
            response.setLastUsedDate(lastUsedDate);
            qdsdList.add(response);
        }

        return qdsdList;
    }


    // Fetch individual QDSD details
    public QdsdDetailsResponse getQdsdDetails(Long id) {

        Object[] row = qdsdManagerRepository.getQdsdDetailsById(id);

        if (row == null) {
            return null;
        }

        return new QdsdDetailsResponse(
                toLong(row[0]),
                toStringValue(row[1]),
                formatDate(row[2]),
                formatDate(row[3]),
                toStringValue(row[4]),
                toStringValue(row[5]),
                toStringValue(row[6]),
                toStringValue(row[7]),
                toStringValue(row[8]),
                toStringValue(row[9]),
                toStringValue(row[10]),
                toStringValue(row[11]),
                toStringValue(row[12]),
                toStringValue(row[13]),
                toStringValue(row[14]),
                toStringValue(row[15]),
                toStringValue(row[16]),
                formatDate(row[17]),
                PiiMasking.name(toStringValue(row[18])),
                PiiMasking.email(toStringValue(row[19])),
                PiiMasking.mobile(toStringValue(row[20])),
                toStringValue(row[21]),
                PiiMasking.name(toStringValue(row[22])),
                toStringValue(row[23]),
                toStringValue(row[24]),
                toStringValue(row[25]),
                formatDate(row[26]),
                formatDate(row[27]),
                toStringValue(row[28]),
                toStringValue(row[29]),
                toStringValue(row[30]),
                formatDate(row[31]),
                toStringValue(row[32]),
                formatDate(row[33]),
                formatDate(row[34]),
                toStringValue(row[35]),
                PiiMasking.name(toStringValue(row[36])),
                toStringValue(row[37]),
                toStringValue(row[38]),
                // Calculated status fields
                toStringValue(row[39]),
                toStringValue(row[40]),
                formatDate(row[41])
        );
    }


    // Fetch Download History for an individual QDSD
    public List<DownloadHistoryResponse> getDownloadHistory(Long qdsdId) {


        List<Object[]> results = qdsdManagerRepository.getDownloadHistoryByQdsdId(qdsdId);
        List<DownloadHistoryResponse> historyList = new ArrayList<>();

        for (Object[] row : results) {
            DownloadHistoryResponse response = new DownloadHistoryResponse(
                    toLong(row[0]),
                    formatDate(row[1]),
                    toStringValue(row[2]),
                    toStringValue(row[3]),
                    PiiMasking.name(toStringValue(row[4])),
                    toLong(row[5]),
                    toStringValue(row[6])
            );
            historyList.add(response);
        }

        return historyList;
    }


    // Fetch Error Logs for an individual QDSD
    public List<ErrorLogResponse> getErrorLogs(Long qdsdId) {


        List<Object[]> results = new ArrayList<>(
                qdsdManagerRepository.getErrorLogsByQdsdId(qdsdId)
        );
        for (Object[] orphan : qdsdManagerRepository.getOrphanExpiredSignings(qdsdId)) {
            results.add(new Object[] {
                    orphan[0],
                    orphan[1],
                    orphan[2],
                    orphan[3],
                    orphan[4],
                    orphan[6],
                    orphan[7]
            });
        }
        results.sort((left, right) -> {
            OffsetDateTime leftAt = toOffsetDateTime(left.length > 6 ? left[6] : null);
            OffsetDateTime rightAt = toOffsetDateTime(right.length > 6 ? right[6] : null);
            if (leftAt == null && rightAt == null) {
                return 0;
            }
            if (leftAt == null) {
                return 1;
            }
            if (rightAt == null) {
                return -1;
            }
            int compared = rightAt.compareTo(leftAt);
            if (compared != 0) {
                return compared;
            }
            Long leftId = toLong(left[0]);
            Long rightId = toLong(right[0]);
            if (leftId == null || rightId == null) {
                return 0;
            }
            return Long.compare(rightId, leftId);
        });
        List<ErrorLogResponse> errorLogList = new ArrayList<>();

        for (Object[] row : results) {
            ErrorLogResponse response = new ErrorLogResponse(
                    toLong(row[0]),
                    formatDate(row[1]),
                    toStringValue(row[2]),
                    PiiMasking.name(toStringValue(row[3])),
                    toStringValue(row[4]),
                    toStringValue(row[5])
            );
            errorLogList.add(response);
        }


        return errorLogList;
    }


    // Fetch actual Signing History for an individual QDSD
    // Repository must return id, date, document, status, signed_by, error, sort_at.
    public List<SigningHistoryResponse> getSigningHistory(Long qdsdId) {


        List<Object[]> results = new ArrayList<>(
                qdsdManagerRepository.getSigningHistoryByQdsdId(qdsdId)
        );
        for (Object[] orphan : qdsdManagerRepository.getOrphanExpiredSignings(qdsdId)) {
            results.add(new Object[] {
                    orphan[0],
                    orphan[1],
                    orphan[4],
                    orphan[2],
                    orphan[3],
                    orphan[6],
                    orphan[7]
            });
        }
        results.sort((left, right) -> {
            OffsetDateTime leftAt = toOffsetDateTime(left.length > 6 ? left[6] : null);
            OffsetDateTime rightAt = toOffsetDateTime(right.length > 6 ? right[6] : null);
            if (leftAt == null && rightAt == null) {
                return 0;
            }
            if (leftAt == null) {
                return 1;
            }
            if (rightAt == null) {
                return -1;
            }
            int compared = rightAt.compareTo(leftAt);
            if (compared != 0) {
                return compared;
            }
            Long leftId = toLong(left[0]);
            Long rightId = toLong(right[0]);
            if (leftId == null || rightId == null) {
                return 0;
            }
            return Long.compare(rightId, leftId);
        });
        List<SigningHistoryResponse> historyList = new ArrayList<>();

        for (Object[] row : results) {
            SigningHistoryResponse response = new SigningHistoryResponse(
                    toLong(row[0]),
                    formatDate(row[1]) != null ? formatDate(row[1]) : toStringValue(row[1]),
                    toStringValue(row[2]),
                    toStringValue(row[3]),
                    PiiMasking.name(toStringValue(row[4])),
                    toStringValue(row[5])
            );
            historyList.add(response);
        }

        return historyList;
    }


    // Fetch active pairing statuses for the status filter
    public List<String> getPairingStatuses() {
        return qdsdManagerRepository.getActivePairingStatuses();
    }


    // Fetch Activity History for an individual QDSD
    public List<ActivityHistoryResponse> getActivityHistory(Long qdsdId) {


        List<Object[]> results = new ArrayList<>(
                qdsdManagerRepository.getActivityHistoryByQdsdId(qdsdId)
        );
        results.addAll(qdsdManagerRepository.getOrphanExpiredSignings(qdsdId));
        results.sort((left, right) -> {
            OffsetDateTime leftAt = toOffsetDateTime(left[7]);
            OffsetDateTime rightAt = toOffsetDateTime(right[7]);
            if (leftAt == null && rightAt == null) {
                return 0;
            }
            if (leftAt == null) {
                return 1;
            }
            if (rightAt == null) {
                return -1;
            }
            int compared = rightAt.compareTo(leftAt);
            if (compared != 0) {
                return compared;
            }
            Long leftId = toLong(left[0]);
            Long rightId = toLong(right[0]);
            if (leftId == null || rightId == null) {
                return 0;
            }
            return Long.compare(rightId, leftId);
        });

        List<ActivityHistoryResponse> activityList = new ArrayList<>();

        for (Object[] row : results) {
            ActivityHistoryResponse response = new ActivityHistoryResponse(
                    toLong(row[0]),
                    formatDate(row[1]),
                    toStringValue(row[2]),
                    PiiMasking.name(toStringValue(row[3])),
                    toStringValue(row[4]),
                    toStringValue(row[5]),
                    toStringValue(row[6]),
                    toOffsetDateTime(row[7])
            );
            activityList.add(response);
        }

        return activityList;
    }

    @org.springframework.transaction.annotation.Transactional
    public void suspendQdsd(Long id) {
        Object[] row = requireStatusRow(id);
        String status = toStringValue(row[1]);
        if (status != null && "suspended".equalsIgnoreCase(status.trim())) {
            throw new IllegalArgumentException("This QDSD is already suspended.");
        }
        qdsdManagerRepository.updateQdsdStatus(id, (short) 3);
    }

    @org.springframework.transaction.annotation.Transactional
    public void reactivateQdsd(Long id) {
        Object[] row = requireStatusRow(id);
        String status = toStringValue(row[1]);
        if (status == null || !"suspended".equalsIgnoreCase(status.trim())) {
            throw new IllegalArgumentException("This QDSD is not suspended.");
        }
        boolean paired = row[2] != null && row[3] != null;
        qdsdManagerRepository.updateQdsdStatus(id, paired ? (short) 2 : (short) 1);
    }

    private Object[] requireStatusRow(Long id) {
        Object[] row = qdsdManagerRepository.getQdsdStatusRow(id);
        if (row == null) {
            throw new IllegalArgumentException("The requested QDSD record was not found.");
        }
        return row;
    }


    // Convert Object to Long
    private Long toLong(Object value) {
        return value != null ? ((Number) value).longValue() : null;
    }


    // Convert Object to String
    private String toStringValue(Object value) {
        return value != null ? value.toString() : null;
    }

    // Activity History shows a host when one is stored. Blank hosts are labeled clearly.
    private String hostDetailsOrNotApplicable(String hostDetails) {
        if (hostDetails == null || hostDetails.isBlank()
                || "-".equals(hostDetails.trim())
                || "—".equals(hostDetails.trim())) {
            return "Not applicable";
        }
        return hostDetails.trim();
    }


    // Convert raw Last Used value to LocalDate for date filtering
    private LocalDate toLocalDate(Object value) {

        if (value == null) {
            return null;
        }

        if (value instanceof LocalDate date) {
            return date;
        }

        if (value instanceof java.sql.Date date) {
            return date.toLocalDate();
        }

        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime().toLocalDate();
        }

        if (value instanceof LocalDateTime dateTime) {
            return dateTime.toLocalDate();
        }

        if (value instanceof OffsetDateTime dateTime) {
            return dateTime.toLocalDate();
        }

        if (value instanceof ZonedDateTime dateTime) {
            return dateTime.toLocalDate();
        }

        return null;
    }


    // Format date values
    private String formatDate(Object value) {


        if (value == null) {
            return null;
        }

        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime().format(DATE_FORMAT);
        }

        if (value instanceof LocalDateTime dateTime) {
            return dateTime.format(DATE_FORMAT);
        }

        if (value instanceof OffsetDateTime dateTime) {
            return dateTime.format(DATE_FORMAT);
        }

        if (value instanceof ZonedDateTime dateTime) {
            return dateTime.format(DATE_FORMAT);
        }

        return value.toString();
    }

    private OffsetDateTime toOffsetDateTime(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof OffsetDateTime dateTime) {
            return dateTime;
        }
        if (value instanceof Timestamp timestamp) {
            return timestamp.toInstant().atOffset(OffsetDateTime.now().getOffset());
        }
        if (value instanceof java.time.Instant instant) {
            return instant.atOffset(java.time.ZoneOffset.UTC);
        }
        if (value instanceof ZonedDateTime dateTime) {
            return dateTime.toOffsetDateTime();
        }
        if (value instanceof LocalDateTime dateTime) {
            return dateTime.atOffset(java.time.ZoneOffset.UTC);
        }
        return null;
    }
}
