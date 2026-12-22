package com.ascerten.backofficeapplication.service;

import java.util.Base64;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.ascerten.backofficeapplication.dto.FactoryProvisioningDeviceDTO;
import com.ascerten.backofficeapplication.exception.ResourceNotFoundException;
import com.ascerten.backofficeapplication.repository.FactoryProvisioningRepository;

@Service
public class FactoryProvisioningService {

    private final FactoryProvisioningRepository repository;

    public FactoryProvisioningService(FactoryProvisioningRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<FactoryProvisioningDeviceDTO> getAllDevices() {
        return repository.findAllDevices()
                .stream()
                .map(this::toDto)
                .toList();
    }

    @Transactional(readOnly = true)
    public FactoryProvisioningDeviceDTO getDevice(String deviceId) {
        Object[] row = repository.findDeviceByQdsdId(deviceId);
        if (row == null) {
            throw new ResourceNotFoundException("Device not found: " + deviceId);
        }
        return toDto(row);
    }

    private FactoryProvisioningDeviceDTO toDto(Object[] row) {
        String publicKey = encodeOrText(row[4]);
        return new FactoryProvisioningDeviceDTO(
                text(row[0]),
                text(row[1]),
                text(row[2]),
                text(row[3]),
                publicKey,
                text(row[5]),
                text(row[6]),
                toInteger(row[7]),
                toOffsetDateTime(row[8]),
                toOffsetDateTime(row[9]),
                text(row[10]),
                toInteger(row[11]),
                toInteger(row[12]),
                toInteger(row[13]),
                text(row[14]),
                publicKeyLabel(row[4], publicKey),
                text(row[15]),
                text(row[16]),
                toBoolean(row[17]),
                text(row[18])
        );
    }

    // Show the first bytes of the stored key as colon-separated hex.
    private String publicKeyLabel(Object raw, String encoded) {
        byte[] bytes = null;
        if (raw instanceof byte[] keyBytes) {
            bytes = keyBytes;
        } else if (encoded != null && !encoded.isBlank()) {
            try {
                bytes = Base64.getDecoder().decode(encoded);
            } catch (IllegalArgumentException ignored) {
                return encoded.length() > 23 ? encoded.substring(0, 23) : encoded;
            }
        }
        if (bytes == null || bytes.length == 0) {
            return null;
        }
        int count = Math.min(8, bytes.length);
        StringBuilder label = new StringBuilder();
        for (int i = 0; i < count; i++) {
            if (i > 0) {
                label.append(':');
            }
            label.append(String.format("%02X", bytes[i]));
        }
        return label.toString();
    }

    private Boolean toBoolean(Object value) {
        if (value instanceof Boolean flag) {
            return flag;
        }
        if (value instanceof Number number) {
            return number.intValue() != 0;
        }
        if (value == null) {
            return null;
        }
        String text = value.toString();
        if ("t".equalsIgnoreCase(text) || "true".equalsIgnoreCase(text) || "1".equals(text)) {
            return true;
        }
        if ("f".equalsIgnoreCase(text) || "false".equalsIgnoreCase(text) || "0".equals(text)) {
            return false;
        }
        return null;
    }

    // public_key may arrive as bytea; attestation/qc are already text from SQL.
    private String encodeOrText(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof byte[] bytes) {
            return Base64.getEncoder().encodeToString(bytes);
        }
        return value.toString();
    }

    private String text(Object value) {
        return value == null ? null : value.toString();
    }

    private Integer toInteger(Object value) {
        return value == null ? null : ((Number) value).intValue();
    }

    private java.time.OffsetDateTime toOffsetDateTime(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof java.time.OffsetDateTime offsetDateTime) {
            return offsetDateTime;
        }
        if (value instanceof java.sql.Timestamp timestamp) {
            return timestamp.toInstant().atOffset(java.time.ZoneOffset.UTC);
        }
        if (value instanceof java.time.Instant instant) {
            return instant.atOffset(java.time.ZoneOffset.UTC);
        }
        return null;
    }
}
