
package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.enums.SigningStatus;
import com.ascerten.backofficeapplication.service.ReportService;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.LinkedHashMap;
import java.util.Map;

@Controller
public class ReportController {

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

    private void addReportDetails(
            Model model,
            HttpSession session,
            String title,
            String description,
            String reportType,
            Object reportRows) {

        addUserDetails(model, session);

        model.addAttribute("reportTitle", title);
        model.addAttribute("reportDescription", description);
        model.addAttribute("reportType", reportType);
        model.addAttribute("reportRows", reportRows);
    }

    @GetMapping("/report")
    public String showReports(Model model, HttpSession session) {

        addUserDetails(model, session);

        return "report";
    }

    // Provisioning Report
    @GetMapping("/report/provisioning")
    public String showProvisioningReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "Provisioning report",
                "Where every device is in factory provisioning.",
                "provisioning",
                reportService.getQdsdReport()
        );

        return "report-detail";
    }

    // QDSD Usage Report
    @GetMapping("/report/qdsd-usage")
    public String showQdsdUsageReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "QDSD usage report",
                "Operations, successes and failures per QDSD.",
                "usage",
                reportService.getQdsdUsageReport()
        );

        return "report-detail";
    }

    // Device Report
    @GetMapping("/report/device")
    public String showDeviceReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "Device inventory report",
                "Devices, serials and who they're assigned to.",
                "device",
                reportService.getDeviceReport()
        );

        return "report-detail";
    }

    // Failure Report
    @GetMapping("/report/failure")
    public String showFailureReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "Failure report",
                "Failed provisioning, DSC downloads and signing in one place.",
                "failure",
                reportService.getFailureReport()
        );

        return "report-detail";
    }

    // DSC Download Report
    @GetMapping("/report/dsc-download")
    public String showDscDownloadReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "DSC download report",
                "Every DSC download attempt with its result and error.",
                "download",
                reportService.getDscDownloadReport()
        );

        return "report-detail";
    }

    // Signing Report
    @GetMapping("/report/signing")
    public String showSigningReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "Signing report",
                "Signing requests with result and error details.",
                "signing",
                reportService.getSigningReport()
        );

        // Status code to display label (for example 25 -> Expired),
        // used for both the table cells and the status filter.
        Map<String, String> signingStatusLabels = new LinkedHashMap<>();
        for (SigningStatus status : SigningStatus.values()) {
            signingStatusLabels.put(String.valueOf(status.getCode()), status.getDescription());
        }
        model.addAttribute("signingStatusLabels", signingStatusLabels);

        return "report-detail";
    }

    @GetMapping("/report/user")
    public String showUserReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "User report",
                "Back Office users, roles and last login.",
                "users",
                reportService.getUserReport()
        );

        return "report-detail";
    }

    @GetMapping("/report/audit")
    public String showAuditReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "Audit report",
                "Who did what, when — admin, system and Subscriber events.",
                "audit",
                reportService.getQdsdUsageReport()
        );

        return "report-detail";
    }

    @GetMapping("/report/file-download")
    public String showFileDownloadReport(Model model, HttpSession session) {

        addReportDetails(
                model,
                session,
                "File download report",
                "Guides, certificates, firmware packages and report exports downloaded from the platform.",
                "files",
                reportService.getDscDownloadReport()
        );

        return "report-detail";
    }
}
