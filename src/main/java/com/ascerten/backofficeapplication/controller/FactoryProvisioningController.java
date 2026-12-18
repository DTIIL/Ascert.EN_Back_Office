package com.ascerten.backofficeapplication.controller;

import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.ascerten.backofficeapplication.dto.FactoryProvisioningDeviceDTO;
import com.ascerten.backofficeapplication.service.FactoryProvisioningService;
import com.ascerten.backofficeapplication.util.PageSupport;

import jakarta.servlet.http.HttpSession;

@Controller
@RequestMapping("/factoryprovising")
public class FactoryProvisioningController {

    private static final ZoneId INDIA = ZoneId.of("Asia/Kolkata");
    private static final List<String> STATUS_FILTERS =
            List.of("completed", "in progress", "pending", "failed");

    private final FactoryProvisioningService factoryProvisioningService;

    public FactoryProvisioningController(
            FactoryProvisioningService factoryProvisioningService) {
        this.factoryProvisioningService = factoryProvisioningService;
    }

    @GetMapping
    public String factoryProvisioning(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String factory,
            @RequestParam(required = false) String stage,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size,
            Model model,
            HttpSession session) {

        model.addAttribute("userName",
                session.getAttribute("loggedInUserName"));

        model.addAttribute("userRole",
                session.getAttribute("loggedInRoleName"));

        List<FactoryProvisioningDeviceDTO> allDevices =
                factoryProvisioningService.getAllDevices();

        Map<String, Long> statusCounts = new LinkedHashMap<>();
        statusCounts.put("all", (long) allDevices.size());
        for (String chip : STATUS_FILTERS) {
            statusCounts.put(chip, allDevices.stream()
                    .filter(device -> chip.equals(statusChip(device)))
                    .count());
        }

        List<String> factoryOptions = allDevices.stream()
                .map(FactoryProvisioningDeviceDTO::factoryId)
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

        String searchTerm = search == null ? "" : search.trim();
        String selectedStatus = validateStatus(status);
        String selectedFactory = validateOption(factory, factoryOptions);
        Integer selectedStage = parseStage(stage);
        String selectedSort = normalizeSort(sort);
        int pageSize = PageSupport.parsePageSize(size);

        LocalDate parsedFrom = parseDate(fromDate);
        LocalDate parsedTo = parseDate(toDate);
        boolean invalidRange = parsedFrom != null
                && parsedTo != null
                && parsedFrom.isAfter(parsedTo);
        LocalDate filterFrom = invalidRange ? null : parsedFrom;
        LocalDate filterTo = invalidRange ? null : parsedTo;

        List<FactoryProvisioningDeviceDTO> filtered = allDevices.stream()
                .filter(device -> selectedStatus == null
                        || selectedStatus.equals(statusChip(device)))
                .filter(device -> selectedFactory == null
                        || selectedFactory.equalsIgnoreCase(
                                nullToEmpty(device.factoryId()).trim()))
                .filter(device -> selectedStage == null
                        || selectedStage.equals(stageNo(device)))
                .filter(device -> matchesSearch(device, searchTerm))
                .filter(device -> matchesDate(device, filterFrom, filterTo))
                .sorted(deviceComparator(selectedSort))
                .collect(Collectors.toList());

        PageSupport.PageResult<FactoryProvisioningDeviceDTO> pageResult =
                PageSupport.page(filtered, PageSupport.parsePage(page), pageSize);

        model.addAttribute("devices", pageResult.items());
        model.addAttribute("statusCounts", statusCounts);
        model.addAttribute("factoryOptions", factoryOptions);
        model.addAttribute("searchTerm", searchTerm);
        model.addAttribute("selectedStatus", selectedStatus == null ? "" : selectedStatus);
        model.addAttribute("selectedFactory", selectedFactory == null ? "" : selectedFactory);
        model.addAttribute("selectedStage", selectedStage == null ? "" : String.valueOf(selectedStage));
        model.addAttribute("selectedSort", selectedSort);
        model.addAttribute("fromDate", filterFrom == null ? "" : filterFrom.toString());
        model.addAttribute("toDate", filterTo == null ? "" : filterTo.toString());
        model.addAttribute("dateError", invalidRange
                ? "From date cannot be later than To date."
                : null);
        model.addAttribute("currentPage", pageResult.page());
        model.addAttribute("totalPages", pageResult.totalPages());
        model.addAttribute("totalRecords", pageResult.totalRecords());
        model.addAttribute("pageSize", pageResult.size());
        model.addAttribute("pageSizeOptions", PageSupport.PAGE_SIZE_OPTIONS);

        return "factory-provisioning";
    }

    @GetMapping("/{deviceId}")
    public String deviceDetails(
            @PathVariable String deviceId,
            Model model,
            HttpSession session) {

        model.addAttribute("userName",
                session.getAttribute("loggedInUserName"));

        model.addAttribute("userRole",
                session.getAttribute("loggedInRoleName"));

        model.addAttribute("device",
                factoryProvisioningService.getDevice(deviceId));

        return "factory-provisioning-details";
    }

    static String statusChip(FactoryProvisioningDeviceDTO device) {
        String life = nullToEmpty(device.lifecycle()).toLowerCase(Locale.ROOT);
        String stat = nullToEmpty(device.status()).toLowerCase(Locale.ROOT);
        int stage = stageNo(device);
        if (stat.contains("fail") || "lost".equals(stat)) {
            return "failed";
        }
        if ("paired".equals(stat)) {
            return "completed";
        }
        if ("personalising".equals(stat) || stage > 1) {
            return "in progress";
        }
        return "pending";
    }

    static int stageNo(FactoryProvisioningDeviceDTO device) {
        String life = nullToEmpty(device.lifecycle()).toLowerCase(Locale.ROOT);
        String stat = nullToEmpty(device.status()).toLowerCase(Locale.ROOT);
        if ("active".equals(life)
                || life.contains("personal")
                || life.contains("lock")
                || "paired".equals(stat)
                || "personalising".equals(stat)) {
            return 3;
        }
        if ("bound".equals(life) || life.contains("register")) {
            return 2;
        }
        return 1;
    }

    private static boolean matchesSearch(
            FactoryProvisioningDeviceDTO device,
            String searchTerm) {
        if (searchTerm == null || searchTerm.isBlank()) {
            return true;
        }
        String needle = searchTerm.toLowerCase(Locale.ROOT);
        return contains(device.deviceId(), needle)
                || contains(device.secureElementId(), needle)
                || contains(device.factoryId(), needle);
    }

    private static boolean matchesDate(
            FactoryProvisioningDeviceDTO device,
            LocalDate from,
            LocalDate to) {
        if (from == null && to == null) {
            return true;
        }
        LocalDate updated = lastUpdatedDate(device);
        if (updated == null) {
            return false;
        }
        if (from != null && updated.isBefore(from)) {
            return false;
        }
        if (to != null && updated.isAfter(to)) {
            return false;
        }
        return true;
    }

    private static LocalDate lastUpdatedDate(FactoryProvisioningDeviceDTO device) {
        var stamp = device.updatedAt() != null ? device.updatedAt() : device.createdAt();
        if (stamp == null) {
            return null;
        }
        return stamp.atZoneSameInstant(INDIA).toLocalDate();
    }

    private static Comparator<FactoryProvisioningDeviceDTO> deviceComparator(String sort) {
        if ("device".equals(sort)) {
            return Comparator.comparing(
                    (FactoryProvisioningDeviceDTO d) -> nullToEmpty(d.deviceId()),
                    String.CASE_INSENSITIVE_ORDER
            );
        }
        if ("factory".equals(sort)) {
            return Comparator.comparing(
                    (FactoryProvisioningDeviceDTO d) -> nullToEmpty(d.factoryId()),
                    String.CASE_INSENSITIVE_ORDER
            );
        }
        if ("stage".equals(sort)) {
            return Comparator.comparingInt(FactoryProvisioningController::stageNo);
        }
        return Comparator.comparingLong(
                (FactoryProvisioningDeviceDTO d) -> {
                    var stamp = d.updatedAt() != null ? d.updatedAt() : d.createdAt();
                    return stamp == null ? 0L : stamp.toInstant().toEpochMilli();
                }
        ).reversed();
    }

    private static String normalizeSort(String sort) {
        if ("device".equals(sort) || "factory".equals(sort) || "stage".equals(sort)) {
            return sort;
        }
        return "updated-desc";
    }

    private static String validateStatus(String status) {
        if (status == null || status.isBlank()) {
            return null;
        }
        String trimmed = status.trim().toLowerCase(Locale.ROOT);
        return STATUS_FILTERS.stream()
                .filter(option -> option.equals(trimmed))
                .findFirst()
                .orElse(null);
    }

    private static String validateOption(String selected, List<String> allowed) {
        if (selected == null || selected.isBlank() || allowed == null) {
            return null;
        }
        String trimmed = selected.trim();
        return allowed.stream()
                .filter(Objects::nonNull)
                .filter(option -> option.equalsIgnoreCase(trimmed))
                .findFirst()
                .orElse(null);
    }

    private static Integer parseStage(String stage) {
        if (stage == null || stage.isBlank()) {
            return null;
        }
        try {
            int value = Integer.parseInt(stage.trim());
            return value >= 1 && value <= 3 ? value : null;
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private static LocalDate parseDate(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(value.trim());
        } catch (DateTimeParseException exception) {
            return null;
        }
    }

    private boolean hasText(String value) {
        return value != null && !value.isBlank();
    }

    private static boolean contains(String value, String needle) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(needle);
    }

    private static String nullToEmpty(String value) {
        return value == null ? "" : value;
    }
}
