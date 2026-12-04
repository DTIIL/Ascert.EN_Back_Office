package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.dto.DashboardResponse;
import com.ascerten.backofficeapplication.service.DashboardService;

import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;

@Controller
public class DashboardController {

    private final DashboardService dashboardService;

    public DashboardController(DashboardService dashboardService) {
        this.dashboardService = dashboardService;
    }

    @GetMapping("/dashboard")
    public String dashboard(
            @RequestParam(required = false) String from,
            @RequestParam(required = false) String to,
            HttpSession session,
            Model model) {

        model.addAttribute(
                "userName",
                session.getAttribute("loggedInUserName")
        );

        model.addAttribute(
                "userRole",
                session.getAttribute("loggedInRoleName")
        );

        LocalDate today = dashboardService.today();
        LocalDate defaultFrom = today.minusDays(DashboardService.DEFAULT_RANGE_DAYS - 1L);
        LocalDate fromDate = parseDate(from);
        LocalDate toDate = parseDate(to);
        String dateError = null;

        boolean requested = hasText(from) || hasText(to);
        if (!requested) {
            fromDate = defaultFrom;
            toDate = today;
        } else if (fromDate == null || toDate == null) {
            dateError = DashboardService.INVALID_DATE_MESSAGE;
            fromDate = defaultFrom;
            toDate = today;
        } else if (fromDate.isAfter(toDate)) {
            dateError = DashboardService.DATE_ORDER_MESSAGE;
            fromDate = defaultFrom;
            toDate = today;
        } else if (DashboardService.longerThanMax(fromDate, toDate)) {
            dateError = DashboardService.DATE_LENGTH_MESSAGE;
            fromDate = defaultFrom;
            toDate = today;
        }

        DashboardResponse dashboardData =
                dashboardService.getDashboardData(fromDate, toDate);

        model.addAttribute("dashboardData", dashboardData);
        model.addAttribute("dateError", dateError);

        return "dashboard";
    }

    private static LocalDate parseDate(String value) {
        if (!hasText(value)) {
            return null;
        }
        try {
            return LocalDate.parse(value.trim());
        } catch (DateTimeParseException exception) {
            return null;
        }
    }

    private static boolean hasText(String value) {
        return value != null && !value.isBlank();
    }
}
