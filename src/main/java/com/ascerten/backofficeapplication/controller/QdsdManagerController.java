package com.ascerten.backofficeapplication.controller;


import com.ascerten.backofficeapplication.dto.QdsdManagerResponse;
import com.ascerten.backofficeapplication.dto.QdsdDetailsResponse;
import com.ascerten.backofficeapplication.dto.QdsdHistoryEvent;
import com.ascerten.backofficeapplication.dto.DownloadHistoryResponse;
import com.ascerten.backofficeapplication.dto.SigningHistoryResponse;
import com.ascerten.backofficeapplication.dto.ErrorLogResponse;
import com.ascerten.backofficeapplication.dto.ActivityHistoryResponse;
import com.ascerten.backofficeapplication.service.QdsdManagerService;
import com.ascerten.backofficeapplication.util.PageSupport;
import com.ascerten.backofficeapplication.util.PiiMasking;


import jakarta.servlet.http.HttpSession;


import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;


import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;


@Controller
public class QdsdManagerController {

    private static final int DEFAULT_PAGE_SIZE = 10;

    private static final List<Integer> PAGE_SIZE_OPTIONS = List.of(10, 25, 50);


    // Values produced by the download_status CASE in QdsdManagerRepository
    private static final List<String> DOWNLOAD_STATUSES = List.of(
            "Downloaded",
            "Pending",
            "Download Failed"
    );


    // Values produced by the qdsd_status CASE in QdsdManagerRepository;
    // any other value is the raw lifecycle and is added from the data.
    private static final List<String> DERIVED_QDSD_STATUSES = List.of(
            "Ready",
            "Waiting for DSC",
            "Error",
            "Suspended",
            "Lost",
            "Personalising",
            "MANUFACTURING",
            "UNASSIGNED"
    );

    static final String INVALID_DATE_MESSAGE =
            "Enter dates as YYYY-MM-DD. The invalid date was not applied.";

    static final String DATE_RANGE_MESSAGE =
            "From Date cannot be later than To Date. The date filter was not applied.";


    private final QdsdManagerService qdsdManagerService;


    public QdsdManagerController(QdsdManagerService qdsdManagerService) {
        this.qdsdManagerService = qdsdManagerService;
    }


    // QDSD Manager List Page
    @GetMapping("/qdsdmanager")
    public String qdsdManager(
            HttpSession session,
            Model model,
            @RequestParam(defaultValue = "") String search,
            @RequestParam(required = false) String pairingStatus,
            @RequestParam(required = false) String downloadStatus,
            @RequestParam(required = false) String qdsdStatus,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String organization,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        int pageSize = parsePageSize(size);

        // Get logged-in user details from session
        model.addAttribute("userName", session.getAttribute("loggedInUserName"));
        model.addAttribute("userRole", session.getAttribute("loggedInRoleName"));

        // Fetch all QDSD records
        List<QdsdManagerResponse> allQdsds = qdsdManagerService.getQdsdList();
        List<QdsdManagerResponse> qdsdList = allQdsds;

        Map<String, Long> statusCounts = new LinkedHashMap<>();
        statusCounts.put("all", (long) allQdsds.size());
        statusCounts.put("ready", countStatus(allQdsds, "Ready"));
        statusCounts.put("waiting", countStatus(allQdsds, "Waiting for DSC"));
        statusCounts.put("failed", allQdsds.stream()
                .filter(qdsd -> "Download Failed".equalsIgnoreCase(qdsd.getDownloadStatus()))
                .count());
        statusCounts.put("notPaired", allQdsds.stream()
                .filter(qdsd -> "Not Paired".equalsIgnoreCase(qdsd.getPairingStatus()))
                .count());
        statusCounts.put("suspended", countStatus(allQdsds, "Suspended"));

        List<String> organizationOptions = allQdsds.stream()
                .map(QdsdManagerResponse::getOrganization)
                .filter(this::hasText)
                .map(String::trim)
                .collect(Collectors.toMap(
                        value -> value.toLowerCase(Locale.ROOT),
                        value -> value,
                        (first, ignored) -> first,
                        LinkedHashMap::new
                ))
                .values()
                .stream()
                .sorted(String.CASE_INSENSITIVE_ORDER)
                .collect(Collectors.toList());
        String selectedOrganization = validateStatus(organization, organizationOptions);
        String selectedSort = "subscriber".equals(sort) || "qdsd".equals(sort) ? sort : "lastUsed";

        // Build filter options from the database and the loaded records
        List<String> pairingStatusOptions = qdsdManagerService.getPairingStatuses();
        List<String> qdsdStatusOptions = buildQdsdStatusOptions(qdsdList);

        // Validate selected filter values
        String selectedPairingStatus = validateStatus(pairingStatus, pairingStatusOptions);
        String selectedDownloadStatus = validateStatus(downloadStatus, DOWNLOAD_STATUSES);
        String selectedQdsdStatus = validateStatus(qdsdStatus, qdsdStatusOptions);

        // Validate date filters
        LocalDate parsedFromDate = parseDate(fromDate);
        LocalDate parsedToDate = parseDate(toDate);

        boolean invalidDate = (hasText(fromDate) && parsedFromDate == null)
                || (hasText(toDate) && parsedToDate == null);

        String dateError = null;
        boolean applyDateFilter = true;

        if (invalidDate) {
            dateError = INVALID_DATE_MESSAGE;
        }

        if (parsedFromDate != null
                && parsedToDate != null
                && parsedFromDate.isAfter(parsedToDate)) {

            dateError = DATE_RANGE_MESSAGE;
            applyDateFilter = false;
        }

        LocalDate filterFromDate = applyDateFilter ? parsedFromDate : null;
        LocalDate filterToDate = applyDateFilter ? parsedToDate : null;

        // Normalize search text
        String searchTerm = search == null ? "" : search.trim().toLowerCase(Locale.ROOT);

        // Search filtering
        if (!searchTerm.isEmpty()) {
            qdsdList = qdsdList.stream()
                    .filter(qdsd -> contains(qdsd.getQdsdId(), searchTerm)
                            || contains(qdsd.getAssignedUser(), searchTerm)
                            || contains(qdsd.getOrganization(), searchTerm)
                            || contains(qdsd.getPairingStatus(), searchTerm)
                            || contains(qdsd.getDownloadStatus(), searchTerm)
                            || contains(qdsd.getQdsdStatus(), searchTerm))
                    .collect(Collectors.toList());
        }

        // Pairing status filtering
        if (selectedPairingStatus != null) {
            qdsdList = qdsdList.stream()
                    .filter(qdsd -> selectedPairingStatus.equalsIgnoreCase(qdsd.getPairingStatus()))
                    .collect(Collectors.toList());
        }

        // Download status filtering
        if (selectedDownloadStatus != null) {
            qdsdList = qdsdList.stream()
                    .filter(qdsd -> selectedDownloadStatus.equalsIgnoreCase(qdsd.getDownloadStatus()))
                    .collect(Collectors.toList());
        }

        // QDSD status filtering
        if (selectedQdsdStatus != null) {
            qdsdList = qdsdList.stream()
                    .filter(qdsd -> selectedQdsdStatus.equalsIgnoreCase(qdsd.getQdsdStatus()))
                    .collect(Collectors.toList());
        }

        if (selectedOrganization != null) {
            qdsdList = qdsdList.stream()
                    .filter(qdsd -> selectedOrganization.equalsIgnoreCase(
                            qdsd.getOrganization() == null ? "" : qdsd.getOrganization().trim()))
                    .collect(Collectors.toList());
        }

        // Last Used date filtering (inclusive)
        if (filterFromDate != null || filterToDate != null) {
            qdsdList = qdsdList.stream()
                    .filter(qdsd -> {
                        LocalDate lastUsedDate = qdsd.getLastUsedDate();

                        // No Last Used date means the record does not match a date filter
                        if (lastUsedDate == null) {
                            return false;
                        }

                        if (filterFromDate != null && lastUsedDate.isBefore(filterFromDate)) {
                            return false;
                        }

                        if (filterToDate != null && lastUsedDate.isAfter(filterToDate)) {
                            return false;
                        }

                        return true;
                    })
                    .collect(Collectors.toList());
        }


        qdsdList = sortQdsds(qdsdList, selectedSort);

        // Calculate pagination after applying all filters
        int totalRecords = qdsdList.size();
        int totalPages = (totalRecords + pageSize - 1) / pageSize;


        // Prevent invalid page numbers
        int currentPage = parsePage(page);

        if (totalPages == 0) {
            currentPage = 1;
        } else {
            currentPage = Math.max(1, Math.min(currentPage, totalPages));
        }


        int start = (currentPage - 1) * pageSize;
        int end = Math.min(start + pageSize, totalRecords);


        List<QdsdManagerResponse> paginatedList = qdsdList.subList(start, end);

        // Mask subscriber names for display after search/filter/sort so the NEW
        // list page can still search the full assigned user name.
        for (QdsdManagerResponse qdsd : paginatedList) {
            qdsd.setAssignedUser(PiiMasking.name(qdsd.getAssignedUser()));
        }

        // Add data to JSP
        model.addAttribute("qdsdList", paginatedList);
        model.addAttribute("totalRecords", totalRecords);
        model.addAttribute("currentPage", currentPage);
        model.addAttribute("totalPages", totalPages);
        model.addAttribute("pageSize", pageSize);
        model.addAttribute("pageSizeOptions", PAGE_SIZE_OPTIONS);

        model.addAttribute("searchTerm", search == null ? "" : search.trim());

        // Preserve valid date input so the user can correct the range
        model.addAttribute("fromDate", parsedFromDate != null ? parsedFromDate.toString() : "");
        model.addAttribute("toDate", parsedToDate != null ? parsedToDate.toString() : "");
        model.addAttribute("dateError", dateError);

        // Filter options
        model.addAttribute("pairingStatusOptions", pairingStatusOptions);
        model.addAttribute("downloadStatusOptions", DOWNLOAD_STATUSES);
        model.addAttribute("qdsdStatusOptions", qdsdStatusOptions);

        // Preserve selected radio-button values
        model.addAttribute("selectedPairingStatus", selectedPairingStatus);
        model.addAttribute("selectedDownloadStatus", selectedDownloadStatus);
        model.addAttribute("selectedQdsdStatus", selectedQdsdStatus);
        model.addAttribute("organizationOptions", organizationOptions);
        model.addAttribute("selectedOrganization", selectedOrganization);
        model.addAttribute("selectedSort", selectedSort);
        model.addAttribute("statusCounts", statusCounts);

        return "qdsdmanager";
    }


    // QDSD Details Page
    @GetMapping("/qdsdmanager/details/{id}")
    public String qdsdDetails(
            @PathVariable Long id,
            @RequestParam(required = false) String hf,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size,
            HttpSession session,
            Model model) {

        // Get logged-in user details from session
        model.addAttribute("userName", session.getAttribute("loggedInUserName"));
        model.addAttribute("userRole", session.getAttribute("loggedInRoleName"));

        // Fetch QDSD details using database ID
        QdsdDetailsResponse qdsdDetails = qdsdManagerService.getQdsdDetails(id);

        // Handle nonexistent QDSD record
        if (qdsdDetails == null) {
            return "redirect:/qdsdmanager?error=notFound";
        }

        // Fetch Download History
        List<DownloadHistoryResponse> downloadHistory = qdsdManagerService.getDownloadHistory(id);

        // Fetch Signing History
        List<SigningHistoryResponse> signingHistory = qdsdManagerService.getSigningHistory(id);

        // Fetch Error Logs
        List<ErrorLogResponse> errorLogs = qdsdManagerService.getErrorLogs(id);

        // Fetch Activity History
        List<ActivityHistoryResponse> activityHistory = qdsdManagerService.getActivityHistory(id);

        String historyFilter = normalizeHistoryFilter(hf);
        List<QdsdHistoryEvent> filteredEvents = buildHistoryEvents(
                historyFilter,
                downloadHistory,
                signingHistory,
                errorLogs,
                activityHistory
        );
        int historyPageSize = PageSupport.parsePageSize(size);
        PageSupport.PageResult<QdsdHistoryEvent> historyPage = PageSupport.page(
                filteredEvents,
                PageSupport.parsePage(page),
                historyPageSize
        );

        // Add data to JSP
        model.addAttribute("qdsdDetails", qdsdDetails);
        model.addAttribute("downloadHistory", downloadHistory);
        model.addAttribute("signingHistory", signingHistory);
        model.addAttribute("errorLogs", errorLogs);
        model.addAttribute("activityHistory", activityHistory);
        model.addAttribute("historyEvents", historyPage.items());
        model.addAttribute("historyFilter", historyFilter);
        model.addAttribute("historyTotalRecords", historyPage.totalRecords());
        model.addAttribute("historyCurrentPage", historyPage.page());
        model.addAttribute("historyTotalPages", historyPage.totalPages());
        model.addAttribute("historyPageSize", historyPage.size());
        model.addAttribute("pageSizeOptions", PageSupport.PAGE_SIZE_OPTIONS);

        return "qdsdmanager-details";
    }

    @PostMapping("/qdsdmanager/details/{id}/suspend")
    public String suspendQdsd(
            @PathVariable Long id,
            HttpSession session,
            RedirectAttributes redirectAttributes) {
        return changeQdsdSuspension(id, true, session, redirectAttributes);
    }

    @PostMapping("/qdsdmanager/details/{id}/reactivate")
    public String reactivateQdsd(
            @PathVariable Long id,
            HttpSession session,
            RedirectAttributes redirectAttributes) {
        return changeQdsdSuspension(id, false, session, redirectAttributes);
    }

    private String changeQdsdSuspension(
            Long id,
            boolean suspend,
            HttpSession session,
            RedirectAttributes redirectAttributes) {
        String roleName = session.getAttribute("loggedInRoleName") == null
                ? ""
                : session.getAttribute("loggedInRoleName").toString();
        if (roleName.toLowerCase(Locale.ROOT).contains("viewer")) {
            redirectAttributes.addFlashAttribute("error", "You have view-only access.");
            return "redirect:/qdsdmanager/details/" + id;
        }
        try {
            if (suspend) {
                qdsdManagerService.suspendQdsd(id);
                redirectAttributes.addFlashAttribute("success", "QDSD suspended. Signing is blocked.");
            } else {
                qdsdManagerService.reactivateQdsd(id);
                redirectAttributes.addFlashAttribute("success", "QDSD reactivated.");
            }
        } catch (IllegalArgumentException exception) {
            redirectAttributes.addFlashAttribute("error", exception.getMessage());
        }
        return "redirect:/qdsdmanager/details/" + id;
    }

    private List<QdsdHistoryEvent> buildHistoryEvents(
            String historyFilter,
            List<DownloadHistoryResponse> downloadHistory,
            List<SigningHistoryResponse> signingHistory,
            List<ErrorLogResponse> errorLogs,
            List<ActivityHistoryResponse> activityHistory) {

        List<QdsdHistoryEvent> events = new ArrayList<>();
        if ("download".equals(historyFilter) && downloadHistory != null) {
            for (DownloadHistoryResponse history : downloadHistory) {
                events.add(new QdsdHistoryEvent(
                        "download",
                        looksFailed(history.status()),
                        nullToEmpty(history.dateTime()),
                        hasText(history.status()) ? history.status() : "DSC download",
                        hasText(history.errorDetails()) ? history.errorDetails() : "",
                        "",
                        nullToEmpty(history.downloadedBy()),
                        nullToEmpty(history.caName()),
                        history.attempt() == null ? "" : String.valueOf(history.attempt())
                ));
            }
            return events;
        }
        if ("signing".equals(historyFilter) && signingHistory != null) {
            for (SigningHistoryResponse history : signingHistory) {
                events.add(new QdsdHistoryEvent(
                        "signing",
                        looksFailed(history.status()),
                        nullToEmpty(history.signedAt()),
                        hasText(history.status()) ? history.status() : "Signing",
                        hasText(history.errorDetails()) ? history.errorDetails() : "",
                        "",
                        nullToEmpty(history.signedBy()),
                        nullToEmpty(history.document()),
                        ""
                ));
            }
            return events;
        }
        if ("error".equals(historyFilter) && errorLogs != null) {
            for (ErrorLogResponse error : errorLogs) {
                events.add(new QdsdHistoryEvent(
                        "error",
                        true,
                        nullToEmpty(error.dateTime()),
                        hasText(error.status()) ? error.status() : "Error",
                        hasText(error.errorDetails()) ? error.errorDetails() : "",
                        "",
                        nullToEmpty(error.actor()),
                        nullToEmpty(error.file()),
                        ""
                ));
            }
            return events;
        }
        if (activityHistory != null) {
            for (ActivityHistoryResponse activity : activityHistory) {
                events.add(new QdsdHistoryEvent(
                        "activity",
                        looksFailed(activity.activity()),
                        nullToEmpty(activity.dateTime()),
                        hasText(activity.activity()) ? activity.activity() : "Activity",
                        hasText(activity.errorDetails()) ? activity.errorDetails() : "",
                        "",
                        nullToEmpty(activity.actor()),
                        nullToEmpty(activity.file()),
                        nullToEmpty(activity.attempt())
                ));
            }
        }
        return events;
    }

    private static String normalizeHistoryFilter(String hf) {
        if (hf == null || hf.isBlank()) {
            return "all";
        }
        String value = hf.trim().toLowerCase(Locale.ROOT);
        if ("download".equals(value) || "signing".equals(value) || "error".equals(value)) {
            return value;
        }
        return "all";
    }

    private static boolean looksFailed(String status) {
        if (status == null) {
            return false;
        }
        String lower = status.toLowerCase(Locale.ROOT);
        return lower.contains("fail")
                || lower.contains("error")
                || lower.contains("declin")
                || lower.contains("expir")
                || lower.contains("cancel");
    }

    private String joinMeta(String... parts) {
        StringBuilder builder = new StringBuilder();
        for (String part : parts) {
            if (!hasText(part)) {
                continue;
            }
            if (builder.length() > 0) {
                builder.append(" · ");
            }
            builder.append(part.trim());
        }
        return builder.toString();
    }

    private static String nullToEmpty(String value) {
        return value == null ? "" : value;
    }


    // Derived statuses first, then any raw lifecycle values present in the data
    private long countStatus(List<QdsdManagerResponse> qdsdList, String status) {
        return qdsdList.stream()
                .filter(qdsd -> status.equalsIgnoreCase(qdsd.getQdsdStatus()))
                .count();
    }

    private List<QdsdManagerResponse> sortQdsds(List<QdsdManagerResponse> qdsdList, String sort) {
        Comparator<QdsdManagerResponse> comparator;
        if ("subscriber".equals(sort)) {
            comparator = Comparator.comparing(
                    qdsd -> qdsd.getAssignedUser() == null ? "" : qdsd.getAssignedUser(),
                    String.CASE_INSENSITIVE_ORDER);
        } else if ("qdsd".equals(sort)) {
            comparator = Comparator.comparing(
                    qdsd -> qdsd.getQdsdId() == null ? "" : qdsd.getQdsdId(),
                    String.CASE_INSENSITIVE_ORDER);
        } else {
            comparator = Comparator.comparing(
                    QdsdManagerResponse::getLastUsedDate,
                    Comparator.nullsLast(Comparator.reverseOrder()));
        }
        return qdsdList.stream().sorted(comparator).collect(Collectors.toList());
    }

    private List<String> buildQdsdStatusOptions(List<QdsdManagerResponse> qdsdList) {

        List<String> options = new ArrayList<>(DERIVED_QDSD_STATUSES);

        qdsdList.stream()
                .map(QdsdManagerResponse::getQdsdStatus)
                .filter(Objects::nonNull)
                .filter(status -> !status.isBlank())
                .filter(status -> options.stream().noneMatch(status::equalsIgnoreCase))
                .distinct()
                .sorted(String.CASE_INSENSITIVE_ORDER)
                .forEach(options::add);

        return options;
    }


    // Parse yyyy-MM-dd; returns null for blank or invalid input
    private LocalDate parseDate(String value) {

        if (!hasText(value)) {
            return null;
        }

        try {
            return LocalDate.parse(value.trim());
        } catch (DateTimeParseException exception) {
            return null;
        }
    }


    // Parse the page number; invalid input falls back to the first page
    private int parsePage(String value) {

        if (!hasText(value)) {
            return 1;
        }

        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException exception) {
            return 1;
        }
    }


    // Parse the page size; only 10, 25 and 50 are allowed, anything else uses the default
    private int parsePageSize(String value) {

        if (!hasText(value)) {
            return DEFAULT_PAGE_SIZE;
        }

        try {
            int parsed = Integer.parseInt(value.trim());
            return PAGE_SIZE_OPTIONS.contains(parsed) ? parsed : DEFAULT_PAGE_SIZE;
        } catch (NumberFormatException exception) {
            return DEFAULT_PAGE_SIZE;
        }
    }


    private boolean hasText(String value) {
        return value != null && !value.isBlank();
    }


    // Validate one selected status against allowed values
    private String validateStatus(String selectedStatus, List<String> allowedStatuses) {

        if (selectedStatus == null || selectedStatus.isBlank()) {
            return null;
        }

        String trimmedStatus = selectedStatus.trim();

        return allowedStatuses.stream()
                .filter(status -> status.equalsIgnoreCase(trimmedStatus))
                .findFirst()
                .orElse(null);
    }


    // Check whether a field contains the search text
    private boolean contains(String value, String searchTerm) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(searchTerm);
    }
}
