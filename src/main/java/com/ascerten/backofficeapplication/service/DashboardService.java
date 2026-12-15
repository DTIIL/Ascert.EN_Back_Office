package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.dto.DashboardAttentionItem;
import com.ascerten.backofficeapplication.dto.DashboardResponse;
import com.ascerten.backofficeapplication.repository.DashboardRepository;
import com.ascerten.backofficeapplication.util.PiiMasking;

import org.springframework.stereotype.Service;

import java.time.Instant;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class DashboardService {

    public static final ZoneId ZONE = ZoneId.of("Asia/Kolkata");

    public static final int DEFAULT_RANGE_DAYS = 30;

    public static final int MAX_RANGE_DAYS = 366;

    public static final String INVALID_DATE_MESSAGE =
            "Enter dates as YYYY-MM-DD. The invalid date was not applied.";

    public static final String DATE_ORDER_MESSAGE =
            "From Date cannot be later than To Date. The date filter was not applied.";

    public static final String DATE_LENGTH_MESSAGE =
            "Date range cannot be longer than 366 days. The date filter was not applied.";

    private static final DateTimeFormatter DAY_MONTH =
            DateTimeFormatter.ofPattern("d MMM", Locale.ENGLISH);

    private static final DateTimeFormatter DAY_MONTH_YEAR =
            DateTimeFormatter.ofPattern("dd MMM yyyy", Locale.ENGLISH);

    private static final DateTimeFormatter ATTEMPT =
            DateTimeFormatter.ofPattern("dd MMM, hh:mm a", Locale.ENGLISH);

    private static final DateTimeFormatter PAIRED_DAY =
            DateTimeFormatter.ofPattern("dd MMM", Locale.ENGLISH);

    private final DashboardRepository dashboardRepository;

    public DashboardService(DashboardRepository dashboardRepository) {
        this.dashboardRepository = dashboardRepository;
    }

    public LocalDate today() {
        return LocalDate.now(ZONE);
    }

    public DashboardResponse getDashboardData(LocalDate from, LocalDate to) {

        List<Object[]> downloadWeeks =
                dashboardRepository.getWeeklyDownloads(from, to);
        List<Object[]> signingWeeks =
                dashboardRepository.getWeeklySigning(from, to);
        Object[] statuses = dashboardRepository.getQdsdStatusCounts();

        List<String> labels = new ArrayList<>();
        List<Long> downloadOk = new ArrayList<>();
        List<Long> downloadBad = new ArrayList<>();
        long downloadSucceeded = 0;
        long downloadFailed = 0;

        for (Object[] row : downloadWeeks) {
            LocalDate weekStart = toLocalDate(row[0]);
            long ok = toLong(row[1]);
            long bad = toLong(row[2]);
            labels.add(weekLabel(weekStart, from, to));
            downloadOk.add(ok);
            downloadBad.add(bad);
            downloadSucceeded += ok;
            downloadFailed += bad;
        }

        Map<LocalDate, long[]> signingByWeek = new LinkedHashMap<>();
        for (Object[] row : signingWeeks) {
            signingByWeek.put(toLocalDate(row[0]), new long[] {toLong(row[1]), toLong(row[2])});
        }

        List<Long> signedByWeek = new ArrayList<>();
        List<Long> signingFailedByWeek = new ArrayList<>();
        long signed = 0;
        long signingFailed = 0;

        for (Object[] row : downloadWeeks) {
            long[] counts = signingByWeek.getOrDefault(toLocalDate(row[0]), new long[] {0, 0});
            signedByWeek.add(counts[0]);
            signingFailedByWeek.add(counts[1]);
            signed += counts[0];
            signingFailed += counts[1];
        }

        long operations = downloadSucceeded + downloadFailed + signed + signingFailed;
        int successRate = operations == 0
                ? 0
                : (int) Math.round((downloadSucceeded + signed) * 100.0 / operations);

        long qdsdTotal = toLong(statuses[0]);
        long paired = toLong(statuses[1]);
        long ready = toLong(statuses[2]);
        long waiting = toLong(statuses[3]);
        long downloadFailedStatus = toLong(statuses[4]);
        long suspended = toLong(statuses[5]);
        long lost = toLong(statuses[6]);
        long personalising = toLong(statuses[7]);
        long manufacturing = toLong(statuses[8]);
        long unassigned = toLong(statuses[9]);
        long otherStatus = toLong(statuses[10]);

        List<DashboardAttentionItem> attention = new ArrayList<>();
        attention.addAll(downloadAttention(from, to));
        DashboardAttentionItem waitingItem = waitingAttention();
        if (waitingItem != null) {
            attention.add(waitingItem);
        }
        DashboardAttentionItem expiredItem = expiredAttention(from, to);
        if (expiredItem != null) {
            attention.add(expiredItem);
        }

        return new DashboardResponse(
                downloadSucceeded,
                downloadFailed,
                signed,
                signingFailed,
                successRate,
                qdsdTotal,
                paired,
                ready,
                waiting,
                downloadFailedStatus,
                suspended,
                lost,
                personalising,
                manufacturing,
                unassigned,
                otherStatus,
                percent(ready, qdsdTotal),
                percent(waiting, qdsdTotal),
                percent(downloadFailedStatus, qdsdTotal),
                percent(suspended, qdsdTotal),
                percent(lost, qdsdTotal),
                percent(personalising, qdsdTotal),
                percent(manufacturing, qdsdTotal),
                percent(unassigned, qdsdTotal),
                percent(otherStatus, qdsdTotal),
                labels,
                downloadOk,
                downloadBad,
                signedByWeek,
                signingFailedByWeek,
                attention,
                salutation(),
                rangeSentence(from, to),
                rangeButtonLabel(from, to),
                from.toString(),
                to.toString()
        );
    }

    public static boolean longerThanMax(LocalDate from, LocalDate to) {
        return ChronoUnit.DAYS.between(from, to) > MAX_RANGE_DAYS;
    }

    private List<DashboardAttentionItem> downloadAttention(LocalDate from, LocalDate to) {

        List<DashboardAttentionItem> items = new ArrayList<>();

        for (Object[] row : dashboardRepository.getRepeatedDownloadFailures(from, to)) {
            long failures = toLong(row[3]);
            String times = failures == 1 ? "time" : "times";
            String title = maskId(text(row[0]))
                    + " · DSC download failed "
                    + failures
                    + " "
                    + times;
            String attempt = formatAttempt(row[4]);
            String detail = join(
                    " · ",
                    PiiMasking.name(text(row[1])),
                    text(row[2]),
                    attempt.isBlank() ? "" : "last attempt " + attempt
            );

            items.add(new DashboardAttentionItem(
                    "/report/dsc-download",
                    "danger",
                    title,
                    detail,
                    "Download failed"
            ));
        }

        return items;
    }

    private DashboardAttentionItem waitingAttention() {

        List<Object[]> rows = dashboardRepository.getWaitingOverSevenDays();
        if (rows.isEmpty()) {
            return null;
        }

        Object[] row = rows.get(0);
        long total = toLong(row[0]);
        if (total <= 0) {
            return null;
        }

        String oldest = join(
                " · ",
                maskId(text(row[1])),
                PiiMasking.name(text(row[2])),
                row[3] == null ? "" : "paired " + formatPairedDay(row[3])
        );

        return new DashboardAttentionItem(
                "/qdsdmanager?qdsdStatus=Waiting%20for%20DSC",
                "warning",
                total + " QDSDs waiting for DSC for more than 7 days",
                oldest.isBlank() ? "" : "Oldest: " + oldest,
                "Waiting"
        );
    }

    private DashboardAttentionItem expiredAttention(LocalDate from, LocalDate to) {

        List<Object[]> rows = dashboardRepository.getExpiredSigningDocuments(from, to);
        long total = 0;
        String topName = "";
        long topCount = 0;

        for (Object[] row : rows) {
            long count = toLong(row[1]);
            total += count;
            if (count > topCount && text(row[0]) != null && !text(row[0]).isBlank()) {
                topCount = count;
                topName = text(row[0]);
            }
        }

        if (total <= 0) {
            return null;
        }

        String detail = "Subscribers did not respond in time";
        if (!topName.isBlank()) {
            detail = detail + " · " + topName + " ×" + topCount;
        }

        String requests = total == 1 ? "request" : "requests";

        return new DashboardAttentionItem(
                "/report/signing",
                "warning",
                total + " signing " + requests + " expired in this range",
                detail,
                "Expired"
        );
    }

    private static int percent(long part, long total) {
        if (total <= 0) {
            return 0;
        }
        return (int) Math.round(part * 100.0 / total);
    }

    private static String salutation() {
        int hour = ZonedDateTime.now(ZONE).getHour();
        if (hour < 12) {
            return "Good morning";
        }
        if (hour < 17) {
            return "Good afternoon";
        }
        return "Good evening";
    }

    private static String rangeSentence(LocalDate from, LocalDate to) {
        if (from.getYear() == to.getYear() && from.getMonth() == to.getMonth()) {
            return String.format(
                    Locale.ENGLISH,
                    "%02d and %02d %s %d",
                    from.getDayOfMonth(),
                    to.getDayOfMonth(),
                    from.format(DateTimeFormatter.ofPattern("MMM", Locale.ENGLISH)),
                    from.getYear()
            );
        }
        return from.format(DAY_MONTH_YEAR) + " and " + to.format(DAY_MONTH_YEAR);
    }

    private static String rangeButtonLabel(LocalDate from, LocalDate to) {
        if (from.getYear() == to.getYear()) {
            return from.format(DateTimeFormatter.ofPattern("dd MMM", Locale.ENGLISH))
                    + " – "
                    + to.format(DAY_MONTH_YEAR);
        }
        return from.format(DAY_MONTH_YEAR) + " – " + to.format(DAY_MONTH_YEAR);
    }

    private static String weekLabel(LocalDate weekStart, LocalDate from, LocalDate to) {
        LocalDate start = weekStart.isBefore(from) ? from : weekStart;
        LocalDate end = weekStart.plusDays(6).isAfter(to) ? to : weekStart.plusDays(6);
        if (start.equals(end)) {
            return start.format(DAY_MONTH_YEAR);
        }
        if (start.getYear() == end.getYear() && start.getMonth() == end.getMonth()) {
            return start.getDayOfMonth() + "–" + end.format(DAY_MONTH);
        }
        if (start.getYear() == end.getYear()) {
            return start.format(DAY_MONTH) + "–" + end.format(DAY_MONTH);
        }
        return start.format(DAY_MONTH_YEAR) + "–" + end.format(DAY_MONTH_YEAR);
    }

    private static String maskId(String id) {
        if (id == null || id.isBlank()) {
            return "Unknown";
        }
        String trimmed = id.trim();
        String tail = trimmed.length() <= 4
                ? trimmed
                : trimmed.substring(trimmed.length() - 4);
        return "•••• " + tail;
    }

    private static String join(String separator, String... parts) {
        StringBuilder builder = new StringBuilder();
        for (String part : parts) {
            if (part == null || part.isBlank()) {
                continue;
            }
            if (!builder.isEmpty()) {
                builder.append(separator);
            }
            builder.append(part.trim());
        }
        return builder.toString();
    }

    private static String formatAttempt(Object value) {
        Instant instant = toInstant(value);
        if (instant == null) {
            return "";
        }
        return ATTEMPT.format(instant.atZone(ZONE));
    }

    private static String formatPairedDay(Object value) {
        Instant instant = toInstant(value);
        if (instant == null) {
            return "";
        }
        return PAIRED_DAY.format(instant.atZone(ZONE));
    }

    private static LocalDate toLocalDate(Object value) {
        if (value instanceof LocalDate date) {
            return date;
        }
        if (value instanceof java.sql.Date date) {
            return date.toLocalDate();
        }
        if (value instanceof java.sql.Timestamp timestamp) {
            return timestamp.toLocalDateTime().toLocalDate();
        }
        throw new IllegalStateException("Unexpected week date: " + value);
    }

    private static Instant toInstant(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof Instant instant) {
            return instant;
        }
        if (value instanceof OffsetDateTime dateTime) {
            return dateTime.toInstant();
        }
        if (value instanceof java.sql.Timestamp timestamp) {
            return timestamp.toInstant();
        }
        if (value instanceof java.util.Date date) {
            return date.toInstant();
        }
        return null;
    }

    private static long toLong(Object value) {
        if (value == null) {
            return 0;
        }
        return ((Number) value).longValue();
    }

    private static String text(Object value) {
        return value == null ? "" : String.valueOf(value);
    }
}
