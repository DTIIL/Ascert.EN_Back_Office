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
        return new FactoryProvisioningDeviceDTO(
                text(row[0]),
                text(row[1]),
                text(row[2]),
                text(row[3]),
                encodeOrText(row[4]),
                text(row[5]),
                text(row[6]),
                toInteger(row[7]),
                toOffsetDateTime(row[8]),
                toOffsetDateTime(row[9]),
                text(row[10]),
                toInteger(row[11]),
                toInteger(row[12]),
                toInteger(row[13])
        );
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
