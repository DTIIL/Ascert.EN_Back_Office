package com.ascerten.backofficeapplication.util;

import java.util.Collections;
import java.util.List;

/**
 * Shared helpers for server-side list pagination (10 / 25 / 50).
 */
public final class PageSupport {

    public static final int DEFAULT_PAGE_SIZE = 10;
    public static final List<Integer> PAGE_SIZE_OPTIONS = List.of(10, 25, 50);

    public record PageResult<T>(
            List<T> items,
            int page,
            int size,
            int totalRecords,
            int totalPages) {
    }

    private PageSupport() {
    }

    public static int parsePage(String value) {
        if (value == null || value.isBlank()) {
            return 1;
        }
        try {
            return Math.max(1, Integer.parseInt(value.trim()));
        } catch (NumberFormatException exception) {
            return 1;
        }
    }

    public static int parsePageSize(String value) {
        if (value == null || value.isBlank()) {
            return DEFAULT_PAGE_SIZE;
        }
        try {
            int parsed = Integer.parseInt(value.trim());
            return PAGE_SIZE_OPTIONS.contains(parsed) ? parsed : DEFAULT_PAGE_SIZE;
        } catch (NumberFormatException exception) {
            return DEFAULT_PAGE_SIZE;
        }
    }

    public static <T> PageResult<T> page(List<T> source, int requestedPage, int pageSize) {
        List<T> list = source == null ? List.of() : source;
        int totalRecords = list.size();
        int totalPages = totalRecords == 0 ? 0 : (totalRecords + pageSize - 1) / pageSize;
        int page = totalPages == 0 ? 1 : Math.min(Math.max(1, requestedPage), totalPages);
        if (totalRecords == 0) {
            return new PageResult<>(List.of(), page, pageSize, 0, 0);
        }
        int start = (page - 1) * pageSize;
        int end = Math.min(start + pageSize, totalRecords);
        return new PageResult<>(
                Collections.unmodifiableList(list.subList(start, end)),
                page,
                pageSize,
                totalRecords,
                totalPages
        );
    }
}
