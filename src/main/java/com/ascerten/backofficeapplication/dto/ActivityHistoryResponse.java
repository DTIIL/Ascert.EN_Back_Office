package com.ascerten.backofficeapplication.dto;

public record ActivityHistoryResponse(
        Long id,
        String dateTime,
        String activity,
        String actor,
        String file,
        String attempt,
        String errorDetails,
        java.time.OffsetDateTime sortAt
) {
}
