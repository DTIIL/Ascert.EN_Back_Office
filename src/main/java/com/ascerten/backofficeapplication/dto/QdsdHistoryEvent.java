package com.ascerten.backofficeapplication.dto;

/**
 * Unified QDSD history timeline entry for server-side filter + pagination.
 */
public record QdsdHistoryEvent(
        String kind,
        boolean error,
        String when,
        String title,
        String detail,
        String meta,
        String actor,
        String file,
        String attempt
) {
}
