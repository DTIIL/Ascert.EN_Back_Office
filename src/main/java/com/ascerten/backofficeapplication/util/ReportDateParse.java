package com.ascerten.backofficeapplication.util;

import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Parses report display dates the same way as report-dates.js.
 */
public final class ReportDateParse {

    private static final Map<String, Integer> MONTHS = Map.ofEntries(
            Map.entry("jan", 1), Map.entry("feb", 2), Map.entry("mar", 3),
            Map.entry("apr", 4), Map.entry("may", 5), Map.entry("jun", 6),
            Map.entry("jul", 7), Map.entry("aug", 8), Map.entry("sep", 9),
            Map.entry("oct", 10), Map.entry("nov", 11), Map.entry("dec", 12)
    );

    private static final Pattern DISPLAY = Pattern.compile(
            "^(\\d{1,2})\\s+([A-Za-z]{3,9})\\.?\\s+(\\d{4})(?:,?\\s+(\\d{1,2}):(\\d{2})(?::(\\d{2}))?(?:\\s*([AaPp])\\.?[Mm]\\.?)?)?$"
    );
    private static final Pattern ISO = Pattern.compile(
            "^(\\d{4})-(\\d{2})-(\\d{2})(?:[T\\s](\\d{2}):(\\d{2})(?::(\\d{2}))?)?"
    );
    private static final Pattern DMY = Pattern.compile(
            "^(\\d{1,2})[/.\\-](\\d{1,2})[/.\\-](\\d{4})$"
    );

    private ReportDateParse() {
    }

    public static String toDateKey(String value) {
        Parsed parsed = parse(value);
        return parsed == null ? "" : parsed.key();
    }

    public static Long toSortValue(String value) {
        Parsed parsed = parse(value);
        return parsed == null ? null : parsed.epochMillis();
    }

    public static LocalDate toLocalDate(String value) {
        String key = toDateKey(value);
        if (key.isBlank()) {
            return null;
        }
        return LocalDate.parse(key);
    }

    private static Parsed parse(String value) {
        if (value == null) {
            return null;
        }
        String text = value.trim();
        if (text.isEmpty() || "—".equals(text) || "-".equals(text)) {
            return null;
        }

        Matcher match = DISPLAY.matcher(text);
        if (match.matches()) {
            Integer month = MONTHS.get(match.group(2).substring(0, 3).toLowerCase(Locale.ROOT));
            if (month == null) {
                return null;
            }
            int hour = match.group(4) == null ? 0 : Integer.parseInt(match.group(4));
            int minute = match.group(5) == null ? 0 : Integer.parseInt(match.group(5));
            int second = match.group(6) == null ? 0 : Integer.parseInt(match.group(6));
            String meridiem = match.group(7) == null ? "" : match.group(7).toUpperCase(Locale.ROOT);
            if (!meridiem.isEmpty()) {
                if (hour < 1 || hour > 12) {
                    return null;
                }
                if ("A".equals(meridiem) && hour == 12) {
                    hour = 0;
                } else if ("P".equals(meridiem) && hour != 12) {
                    hour += 12;
                }
            }
            return build(Integer.parseInt(match.group(3)), month, Integer.parseInt(match.group(1)),
                    hour, minute, second);
        }

        match = ISO.matcher(text);
        if (match.find()) {
            return build(
                    Integer.parseInt(match.group(1)),
                    Integer.parseInt(match.group(2)),
                    Integer.parseInt(match.group(3)),
                    match.group(4) == null ? 0 : Integer.parseInt(match.group(4)),
                    match.group(5) == null ? 0 : Integer.parseInt(match.group(5)),
                    match.group(6) == null ? 0 : Integer.parseInt(match.group(6))
            );
        }

        match = DMY.matcher(text);
        if (match.matches()) {
            return build(
                    Integer.parseInt(match.group(3)),
                    Integer.parseInt(match.group(2)),
                    Integer.parseInt(match.group(1)),
                    0, 0, 0
            );
        }
        return null;
    }

    private static Parsed build(int year, int month, int day, int hour, int minute, int second) {
        try {
            LocalDate date = LocalDate.of(year, month, day);
            long millis = date.atTime(hour, minute, second).toInstant(ZoneOffset.UTC).toEpochMilli();
            return new Parsed(date.toString(), millis);
        } catch (RuntimeException exception) {
            return null;
        }
    }

    private record Parsed(String key, long epochMillis) {
    }
}
