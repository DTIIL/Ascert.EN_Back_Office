package com.ascerten.backofficeapplication.dto;

import java.time.OffsetDateTime;

public record FactoryLotRow(
        String serialNumber,
        String batchId,
        String vendorCode,
        String runningNumber,
        String checkDigit,
        String status,
        OffsetDateTime createdDatetime
) {
}
