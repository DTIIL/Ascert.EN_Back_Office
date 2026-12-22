package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.dto.MaskedReportRow;
import com.ascerten.backofficeapplication.dto.QdsdReportProjection;
import com.ascerten.backofficeapplication.dto.ReportRowProjection;
import com.ascerten.backofficeapplication.enums.SigningStatus;
import com.ascerten.backofficeapplication.service.ReportService;
import com.ascerten.backofficeapplication.util.PageSupport;
import com.ascerten.backofficeapplication.util.PiiMasking;
import com.ascerten.backofficeapplication.util.ReportDateParse;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

@Controller
public class ReportController {

    private static final Pattern COLUMN_SORT = Pattern.compile("^col:(\\d+):(asc|desc)$");

    private final ReportService reportService;

    public ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    private void addUserDetails(Model model, HttpSession session) {
        model.addAttribute("userName",
                session.getAttribute("loggedInUserName"));
        model.addAttribute("userRole",
                session.getAttribute("loggedInRoleName"));
    }

    private record FilterParams(
            String search,
            String status,
            String facet,
            String stage,
            String action,
            String failTab,
            String fromDate,
            String toDate,
            String sort,
            String page,
            String size
    ) {
    }

    private FilterParams filters(
            String search,
            String status,
            String facet,
            String stage,
            String action,
            String failTab,
            String fromDate,
            String toDate,
            String sort,
            String page,
            String size) {
        return new FilterParams(
                search, status, facet, stage, action, failTab,
                fromDate, toDate, sort, page, size
        );
    }

    @GetMapping("/report")
    public ModelAndView showReports(Model model, HttpSession session) {
        addUserDetails(model, session);
        return new ModelAndView("report");
    }

    @GetMapping("/report/provisioning")
    public ModelAndView showProvisioningReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "Provisioning report",
                "Where every device is in factory provisioning.",
                "provisioning",
                reportService.getQdsdReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    @GetMapping("/report/qdsd-usage")
    public ModelAndView showQdsdUsageReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "QDSD usage report",
                "Operations, successes and failures per QDSD.",
                "usage",
                reportService.getQdsdUsageReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    @GetMapping("/report/device")
    public ModelAndView showDeviceReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "Device inventory report",
                "Devices, serials and who they're assigned to.",
                "device",
                reportService.getDeviceReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    @GetMapping("/report/failure")
    public ModelAndView showFailureReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "Failure report",
                "Failed provisioning, DSC downloads and signing in one place.",
                "failure",
                reportService.getFailureReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    @GetMapping("/report/dsc-download")
    public ModelAndView showDscDownloadReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "DSC download report",
                "Every DSC download attempt with its result and error.",
                "download",
                reportService.getDscDownloadReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    @GetMapping("/report/signing")
    public ModelAndView showSigningReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        Map<String, String> signingStatusLabels = new LinkedHashMap<>();
        for (SigningStatus statusCode : SigningStatus.values()) {
            signingStatusLabels.put(String.valueOf(statusCode.getCode()), statusCode.getDescription());
        }

        return renderReport(
                model,
                session,
                "Signing report",
                "Signing requests with result and error details.",
                "signing",
                reportService.getSigningReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                signingStatusLabels
        );
    }

    @GetMapping("/report/user")
    public ModelAndView showUserReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "User report",
                "Back Office users, roles and last login.",
                "users",
                reportService.getUserReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    @GetMapping("/report/audit")
    public ModelAndView showAuditReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "Audit report",
                "Who did what, when — admin, system and Subscriber events.",
                "audit",
                reportService.getAuditReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    @GetMapping("/report/file-download")
    public ModelAndView showFileDownloadReport(
            Model model,
            HttpSession session,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String facet,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String failTab,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size) {

        return renderReport(
                model,
                session,
                "File download report",
                "Subscriber SER file downloads with format, result and document.",
                "files",
                reportService.getFileDownloadReport(),
                filters(search, status, facet, stage, action, failTab, fromDate, toDate, sort, page, size),
                null
        );
    }

    private ModelAndView renderReport(
            Model model,
            HttpSession session,
            String title,
            String description,
            String reportType,
            List<?> rawRows,
            FilterParams params,
            Map<String, String> signingStatusLabels) {

        addUserDetails(model, session);
        model.addAttribute("reportTitle", title);
        model.addAttribute("reportDescription", description);
        model.addAttribute("reportType", reportType);
        if (signingStatusLabels != null) {
            model.addAttribute("signingStatusLabels", signingStatusLabels);
        }

        List<ReportViewRow> allRows = toViewRows(reportType, rawRows, signingStatusLabels);

        if ("download".equals(reportType)) {
            long attempts = allRows.size();
            long ok = allRows.stream().filter(row -> containsIgnoreCase(row.status(), "download")
                    && !containsIgnoreCase(row.status(), "fail")).count();
            long fail = allRows.stream().filter(row -> containsIgnoreCase(row.status(), "fail")).count();
            model.addAttribute("dscAttempts", attempts);
            model.addAttribute("dscOk", ok);
            model.addAttribute("dscFail", fail);
            model.addAttribute("dscWait", Math.max(0, attempts - ok - fail));
        }

        if ("failure".equals(reportType)) {
            long failProv = allRows.stream().filter(row -> "provisioning".equals(row.bucket())).count();
            long failDsc = allRows.stream().filter(row -> "dsc".equals(row.bucket())).count();
            long failSign = allRows.stream().filter(row -> "signing".equals(row.bucket())).count();
            model.addAttribute("failProv", failProv);
            model.addAttribute("failDsc", failDsc);
            model.addAttribute("failSign", failSign);
            model.addAttribute("failAll", failProv + failDsc + failSign);
        }

        model.addAttribute("facetOptions", distinctValues(allRows, ReportViewRow::facet));
        model.addAttribute("stageOptions", distinctValues(allRows, ReportViewRow::stage));
        model.addAttribute("actionOptions", distinctValues(allRows, ReportViewRow::action));
        model.addAttribute("statusOptions", distinctValues(allRows, ReportViewRow::status));

        String searchTerm = params.search() == null ? "" : params.search().trim();
        boolean useStatus = switch (reportType) {
            case "provisioning", "users", "device", "download", "signing", "files" -> true;
            default -> false;
        };
        String selectedStatus = useStatus ? blankToNull(params.status()) : null;
        String selectedFacet = blankToNull(params.facet());
        String selectedStage = blankToNull(params.stage());
        String selectedAction = "audit".equals(reportType) ? blankToNull(params.action()) : null;
        String selectedFailTab = normalizeFailTab(reportType, params.failTab());
        String selectedSort = normalizeSort(params.sort(), reportType);

        boolean useDates = !"device".equals(reportType) && !"users".equals(reportType);
        LocalDate from = useDates ? parseIsoDate(params.fromDate()) : null;
        LocalDate to = useDates ? parseIsoDate(params.toDate()) : null;
        boolean invalidRange = from != null && to != null && from.isAfter(to);
        LocalDate filterFrom = invalidRange ? null : from;
        LocalDate filterTo = invalidRange ? null : to;
        boolean useStage = "files".equals(reportType) || "failure".equals(reportType);

        List<ReportViewRow> filtered = allRows.stream()
                .filter(row -> matchesSearch(row, searchTerm))
                .filter(row -> matchesEquals(row.status(), selectedStatus))
                .filter(row -> matchesEquals(row.facet(), selectedFacet))
                .filter(row -> !useStage || matchesEquals(row.stage(), selectedStage))
                .filter(row -> matchesEquals(row.action(), selectedAction))
                .filter(row -> selectedFailTab == null
                        || selectedFailTab.equalsIgnoreCase(row.bucket()))
                .filter(row -> matchesDate(row, filterFrom, filterTo, reportType))
                .collect(Collectors.toCollection(ArrayList::new));

        sortRows(filtered, selectedSort);

        if (csvRequested()) {
            writeCsv(reportType, filtered);
            return null;
        }

        int pageSize = PageSupport.parsePageSize(params.size());
        PageSupport.PageResult<ReportViewRow> pageResult =
                PageSupport.page(filtered, PageSupport.parsePage(params.page()), pageSize);

        List<Object> pageRows = pageResult.items().stream()
                .map(ReportViewRow::source)
                .collect(Collectors.toList());

        model.addAttribute("reportRows", pageRows);
        model.addAttribute("searchTerm", searchTerm);
        model.addAttribute("selectedStatus", selectedStatus == null ? "" : selectedStatus);
        model.addAttribute("selectedFacet", selectedFacet == null ? "" : selectedFacet);
        model.addAttribute("selectedStage",
                useStage && selectedStage != null ? selectedStage : "");
        model.addAttribute("selectedAction", selectedAction == null ? "" : selectedAction);
        model.addAttribute("selectedFailTab", selectedFailTab == null ? "" : selectedFailTab);
        model.addAttribute("selectedSort", selectedSort);
        model.addAttribute("fromDate", from == null ? "" : from.toString());
        model.addAttribute("toDate", to == null ? "" : to.toString());
        model.addAttribute("dateError", invalidRange
                ? "From Date cannot be later than To Date."
                : null);
        model.addAttribute("currentPage", pageResult.page());
        model.addAttribute("totalPages", pageResult.totalPages());
        model.addAttribute("totalRecords", pageResult.totalRecords());
        model.addAttribute("pageSize", pageResult.size());
        model.addAttribute("pageSizeOptions", PageSupport.PAGE_SIZE_OPTIONS);

        return new ModelAndView("report-detail");
    }

    private record ReportViewRow(
            Object source,
            String searchText,
            String status,
            String facet,
            String stage,
            String action,
            String bucket,
            String filterDate,
            String name,
            List<String> cells
    ) {
    }

    private static List<ReportViewRow> toViewRows(
            String reportType,
            List<?> rawRows,
            Map<String, String> signingStatusLabels) {

        if (rawRows == null || rawRows.isEmpty()) {
            return List.of();
        }
        List<ReportViewRow> rows = new ArrayList<>(rawRows.size());
        for (Object raw : rawRows) {
            if (raw instanceof QdsdReportProjection provisioning) {
                String qdsdId = nullToEmpty(provisioning.getQdsdId());
                String deviceId = nullToEmpty(provisioning.getDeviceId());
                String model = nullToEmpty(provisioning.getDeviceModel());
                String lifecycle = nullToEmpty(provisioning.getLifecycle());
                String status = nullToEmpty(provisioning.getQdsdStatus());
                String updated = nullToEmpty(provisioning.getLastUpdate());
                String factory = nullToEmpty(provisioning.getFactory());
                rows.add(new ReportViewRow(
                        provisioning,
                        join(qdsdId, deviceId, model, factory, lifecycle, status, updated),
                        status,
                        factory,
                        lifecycle,
                        "",
                        "",
                        updated,
                        qdsdId,
                        List.of(qdsdId, model, factory, lifecycle, status, updated)
                ));
                continue;
            }
            if (!(raw instanceof ReportRowProjection item)) {
                continue;
            }
            String rawStatus = item.getStatus();
            String status;
            if ("signing".equals(reportType)) {
                status = "";
                if (rawStatus != null && signingStatusLabels != null) {
                    String label = signingStatusLabels.get(rawStatus.trim());
                    status = label == null ? "" : label;
                }
            } else {
                status = nullToEmpty(rawStatus);
            }
            String facet;
            if ("usage".equals(reportType) || "signing".equals(reportType) || "files".equals(reportType)) {
                facet = item.getSubscriberName();
            } else if ("audit".equals(reportType)) {
                facet = displayActor(item);
            } else if ("users".equals(reportType)) {
                facet = item.getActionName();
            } else if ("download".equals(reportType)) {
                facet = item.getOrganization();
            } else if ("provisioning".equals(reportType)
                    || "device".equals(reportType)
                    || "failure".equals(reportType)) {
                facet = item.getFactory();
            } else {
                facet = item.getOrganization();
            }
            String stage = "";
            if ("files".equals(reportType)) {
                stage = item.getCertificateType();
            } else if ("failure".equals(reportType)) {
                stage = item.getActionName();
            }
            String actionKey = nullToEmpty(item.getActionName()).toLowerCase(Locale.ROOT);
            String bucket = "";
            if ("failure".equals(reportType)) {
                if (actionKey.contains("sign")) {
                    bucket = "signing";
                } else if (actionKey.contains("download") || actionKey.contains("dsc")) {
                    bucket = "dsc";
                } else {
                    bucket = "provisioning";
                }
            }
            String filterDate = "signing".equals(reportType)
                    ? (hasText(item.getSignedDate()) ? item.getSignedDate() : item.getEventDate())
                    : item.getEventDate();
            String searchText;
            if ("users".equals(reportType)) {
                String organization = item.getOrganization();
                String maskedEmail = organization != null && organization.contains("@")
                        ? PiiMasking.email(organization)
                        : null;
                searchText = join(
                        item.getSubscriberName(),
                        organization,
                        maskedEmail,
                        item.getActionName(),
                        item.getStatus(),
                        item.getSignedDate(),
                        filterDate
                );
            } else if (item instanceof MaskedReportRow masked) {
                searchText = join(masked.searchText(), filterDate);
            } else {
                searchText = join(
                        item.getQdsdId(), item.getDeviceId(), item.getDeviceModel(),
                        item.getSubscriberName(), item.getOrganization(), item.getActionName(),
                        item.getStatus(), item.getSerialNumber(), item.getCertificateType(),
                        item.getTransactionId(), item.getDocumentName(), item.getSigningPlatform(),
                        item.getFailureReason(), filterDate
                );
            }
            String name = "audit".equals(reportType)
                    ? displayActor(item)
                    : hasText(item.getSubscriberName())
                    ? item.getSubscriberName().trim()
                    : nullToEmpty(item.getQdsdId());
            rows.add(new ReportViewRow(
                    item,
                    searchText,
                    nullToEmpty(status),
                    nullToEmpty(facet),
                    nullToEmpty(stage),
                    nullToEmpty(item.getActionName()),
                    bucket,
                    nullToEmpty(filterDate),
                    name,
                    cellsFor(reportType, item, nullToEmpty(status))
            ));
        }
        return rows;
    }

    private static List<String> cellsFor(
            String reportType,
            ReportRowProjection item,
            String filterStatus) {
        String signingShown = hasText(filterStatus) ? filterStatus : nullToEmpty(item.getStatus());
        return switch (reportType) {
            case "users" -> {
                String organization = item.getOrganization();
                String email = organization != null && organization.contains("@")
                        ? PiiMasking.email(organization)
                        : organization;
                yield List.of(
                        nullToEmpty(item.getSubscriberName()),
                        nullToEmpty(email),
                        nullToEmpty(item.getActionName()),
                        nullToEmpty(item.getStatus()),
                        nullToEmpty(item.getEventDate()),
                        nullToEmpty(item.getSignedDate())
                );
            }
            case "usage" -> List.of(
                    nullToEmpty(item.getQdsdId()),
                    nullToEmpty(item.getSubscriberName()),
                    nullToEmpty(item.getActionName()),
                    nullToEmpty(item.getEventDate())
            );
            case "audit" -> List.of(
                    displayActor(item),
                    nullToEmpty(item.getActionName()),
                    nullToEmpty(item.getQdsdId()),
                    nullToEmpty(item.getEventDate()),
                    nullToEmpty(item.getFailureReason())
            );
            case "device" -> List.of(
                    nullToEmpty(item.getDeviceId()),
                    nullToEmpty(item.getDeviceModel()),
                    nullToEmpty(item.getQdsdId()),
                    nullToEmpty(item.getSubscriberName()),
                    nullToEmpty(item.getOrganization()),
                    nullToEmpty(item.getFactory()),
                    nullToEmpty(item.getStatus()),
                    nullToEmpty(item.getEventDate())
            );
            case "failure" -> List.of(
                    nullToEmpty(item.getQdsdId()),
                    nullToEmpty(item.getDeviceId()),
                    nullToEmpty(item.getDeviceModel()),
                    nullToEmpty(item.getActionName()),
                    nullToEmpty(item.getFactory()),
                    nullToEmpty(item.getEventDate()),
                    nullToEmpty(item.getFailureReason())
            );
            case "download" -> List.of(
                    nullToEmpty(item.getQdsdId()),
                    nullToEmpty(item.getCertificateType()),
                    nullToEmpty(item.getSerialNumber()),
                    nullToEmpty(item.getDeviceModel()),
                    nullToEmpty(item.getSubscriberName()),
                    nullToEmpty(item.getOrganization()),
                    nullToEmpty(item.getStatus()),
                    nullToEmpty(item.getEventDate()),
                    nullToEmpty(item.getFailureReason())
            );
            case "files" -> List.of(
                    nullToEmpty(item.getCertificateType()),
                    nullToEmpty(item.getDocumentName()),
                    nullToEmpty(item.getQdsdId()),
                    nullToEmpty(item.getSubscriberName()),
                    nullToEmpty(item.getStatus()),
                    nullToEmpty(item.getEventDate()),
                    nullToEmpty(item.getFailureReason())
            );
            case "signing" -> List.of(
                    nullToEmpty(item.getQdsdId()),
                    nullToEmpty(item.getTransactionId()),
                    nullToEmpty(item.getDocumentName()),
                    nullToEmpty(item.getSubscriberName()),
                    nullToEmpty(item.getSigningPlatform()),
                    signingShown,
                    nullToEmpty(item.getSignedDate()),
                    nullToEmpty(item.getFailureReason())
            );
            default -> List.of();
        };
    }

    private static boolean matchesSearch(ReportViewRow row, String searchTerm) {
        if (searchTerm == null || searchTerm.isBlank()) {
            return true;
        }
        return nullToEmpty(row.searchText()).toLowerCase(Locale.ROOT)
                .contains(searchTerm.toLowerCase(Locale.ROOT));
    }

    private static boolean matchesEquals(String actual, String selected) {
        if (selected == null || selected.isBlank()) {
            return true;
        }
        return selected.equalsIgnoreCase(nullToEmpty(actual).trim());
    }

    private static boolean matchesDate(
            ReportViewRow row,
            LocalDate from,
            LocalDate to,
            String reportType) {
        if (from == null && to == null) {
            return true;
        }
        if ("device".equals(reportType) || "users".equals(reportType)) {
            return true;
        }
        LocalDate rowDate = ReportDateParse.toLocalDate(row.filterDate());
        if (rowDate == null) {
            return false;
        }
        if (from != null && rowDate.isBefore(from)) {
            return false;
        }
        if (to != null && rowDate.isAfter(to)) {
            return false;
        }
        return true;
    }

    private static void sortRows(List<ReportViewRow> rows, String sort) {
        if (sort == null || sort.isBlank()) {
            return;
        }
        if ("name-asc".equals(sort)) {
            rows.sort((left, right) -> nullToEmpty(left.name())
                    .compareToIgnoreCase(nullToEmpty(right.name())));
            return;
        }
        if ("date-desc".equals(sort) || "date-asc".equals(sort)) {
            boolean descending = "date-desc".equals(sort);
            rows.sort((left, right) -> compareDates(left.filterDate(), right.filterDate(), descending));
            return;
        }
        Matcher column = COLUMN_SORT.matcher(sort);
        if (!column.matches()) {
            return;
        }
        int index = Integer.parseInt(column.group(1));
        boolean descending = "desc".equals(column.group(2));
        rows.sort((left, right) -> compareColumn(cellAt(left, index), cellAt(right, index), descending));
    }

    private static int compareDates(String leftRaw, String rightRaw, boolean descending) {
        Long left = ReportDateParse.toSortValue(leftRaw);
        Long right = ReportDateParse.toSortValue(rightRaw);
        if (left == null && right == null) {
            return 0;
        }
        if (left == null) {
            return 1;
        }
        if (right == null) {
            return -1;
        }
        return descending ? Long.compare(right, left) : Long.compare(left, right);
    }

    private static int compareColumn(String leftRaw, String rightRaw, boolean descending) {
        String left = leftRaw == null ? "" : leftRaw.trim();
        String right = rightRaw == null ? "" : rightRaw.trim();
        Long dateLeft = ReportDateParse.toSortValue(left);
        Long dateRight = ReportDateParse.toSortValue(right);
        if (dateLeft != null || dateRight != null) {
            if (dateLeft == null) {
                return 1;
            }
            if (dateRight == null) {
                return -1;
            }
            int comparison = Long.compare(dateLeft, dateRight);
            return descending ? -comparison : comparison;
        }
        Double numberLeft = parseNumber(left);
        Double numberRight = parseNumber(right);
        if (numberLeft != null && numberRight != null) {
            int comparison = Double.compare(numberLeft, numberRight);
            return descending ? -comparison : comparison;
        }
        int comparison = left.compareToIgnoreCase(right);
        return descending ? -comparison : comparison;
    }

    private static String cellAt(ReportViewRow row, int index) {
        if (row.cells() == null || index < 0 || index >= row.cells().size()) {
            return "";
        }
        return row.cells().get(index);
    }

    private static Double parseNumber(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Double.valueOf(value.trim());
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private static String normalizeSort(String raw, String reportType) {
        String fallback = "users".equals(reportType) ? "name-asc" : "date-desc";
        if (raw == null) {
            return fallback;
        }
        String sort = raw.trim();
        if (sort.isEmpty()
                || "date-desc".equals(sort)
                || "date-asc".equals(sort)
                || "name-asc".equals(sort)
                || COLUMN_SORT.matcher(sort).matches()) {
            return sort;
        }
        return fallback;
    }

    private static String normalizeFailTab(String reportType, String raw) {
        if (!"failure".equals(reportType) || raw == null || raw.isBlank()) {
            return null;
        }
        String tab = raw.trim().toLowerCase(Locale.ROOT);
        if ("provisioning".equals(tab) || "dsc".equals(tab) || "signing".equals(tab)) {
            return tab;
        }
        return null;
    }

    private static boolean csvRequested() {
        if (!(RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes)) {
            return false;
        }
        return "csv".equalsIgnoreCase(attributes.getRequest().getParameter("export"));
    }

    private static void writeCsv(String reportType, List<ReportViewRow> rows) {
        ServletRequestAttributes attributes =
                (ServletRequestAttributes) RequestContextHolder.currentRequestAttributes();
        HttpServletResponse response = attributes.getResponse();
        if (response == null) {
            return;
        }
        List<String> headers = headersFor(reportType);
        String filename = reportType + "-report.csv";
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");
        try {
            StringBuilder csv = new StringBuilder();
            csv.append('\uFEFF');
            csv.append(headers.stream().map(ReportController::csvCell).collect(Collectors.joining(",")));
            csv.append('\n');
            for (ReportViewRow row : rows) {
                List<String> cells = row.cells() == null ? List.of() : row.cells();
                for (int index = 0; index < headers.size(); index++) {
                    if (index > 0) {
                        csv.append(',');
                    }
                    String value = index < cells.size() ? cells.get(index) : "";
                    csv.append(csvCell(value));
                }
                csv.append('\n');
            }
            response.getWriter().write(csv.toString());
        } catch (IOException exception) {
            throw new UncheckedIOException(exception);
        }
    }

    private static List<String> headersFor(String reportType) {
        return switch (reportType) {
            case "provisioning" -> List.of(
                    "Serial Number", "Model", "Factory", "Current stage", "Status", "Last updated");
            case "users" -> List.of("User", "Email", "Role", "Status", "Created", "Last login");
            case "usage" -> List.of("Serial Number", "Subscriber", "Action", "When");
            case "audit" -> List.of("Actor", "Action", "Serial Number", "When", "Details");
            case "device" -> List.of(
                    "Device ID", "Model", "Serial Number", "Assigned to", "Organisation",
                    "Factory", "State", "Created");
            case "failure" -> List.of(
                    "Serial Number", "Device ID", "Model", "Failure type", "Factory", "Date", "Details");
            case "download" -> List.of(
                    "Serial Number", "Certificate type", "Certificate serial", "Device model",
                    "Subscriber", "Certification Authority", "Status", "Attempted at", "Error details");
            case "files" -> List.of(
                    "File type", "Document Name", "Serial Number", "Subscriber",
                    "Status", "Downloaded at", "Error details");
            case "signing" -> List.of(
                    "Serial Number", "Request ID", "Document Name", "Subscriber",
                    "Signing platform", "Status", "Signed at", "Error details");
            default -> List.of();
        };
    }

    private static String csvCell(String value) {
        String text = value == null ? "" : value;
        if (text.startsWith("=") || text.startsWith("+") || text.startsWith("-") || text.startsWith("@")) {
            text = "'" + text;
        }
        return "\"" + text.replace("\"", "\"\"") + "\"";
    }

    private static List<String> distinctValues(
            List<ReportViewRow> rows,
            java.util.function.Function<ReportViewRow, String> getter) {
        return rows.stream()
                .map(getter)
                .filter(Objects::nonNull)
                .map(String::trim)
                .filter(value -> !value.isEmpty())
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
    }

    private static LocalDate parseIsoDate(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(value.trim());
        } catch (DateTimeParseException exception) {
            return null;
        }
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    private static boolean containsIgnoreCase(String value, String needle) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(needle.toLowerCase(Locale.ROOT));
    }

    private static boolean hasText(String value) {
        return value != null && !value.isBlank();
    }

    private static String displayActor(ReportRowProjection item) {
        if (hasText(item.getSubscriberName())) {
            return item.getSubscriberName().trim();
        }
        return nullToEmpty(item.getActorName());
    }

    private static String nullToEmpty(String value) {
        return value == null ? "" : value;
    }

    private static String join(String... parts) {
        StringBuilder builder = new StringBuilder();
        for (String part : parts) {
            if (!hasText(part)) {
                continue;
            }
            if (builder.length() > 0) {
                builder.append(' ');
            }
            builder.append(part.trim());
        }
        return builder.toString();
    }
}
