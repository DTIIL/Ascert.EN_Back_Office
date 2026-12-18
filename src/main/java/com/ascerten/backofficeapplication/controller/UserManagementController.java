package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.entity.MasterUserRole;
import com.ascerten.backofficeapplication.entity.User;
import com.ascerten.backofficeapplication.service.LoginAuditService;
import com.ascerten.backofficeapplication.service.UserManagementService;
import com.ascerten.backofficeapplication.util.PageSupport;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

@Controller
public class UserManagementController {

    private final UserManagementService userManagementService;
    private final LoginAuditService loginAuditService;

    public UserManagementController(
            UserManagementService userManagementService,
            LoginAuditService loginAuditService) {

        this.userManagementService = userManagementService;
        this.loginAuditService = loginAuditService;
    }

    @GetMapping("/user")
    public String users(
            @RequestParam(required = false) Long editId,
            @RequestParam(required = false) Boolean showForm,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String role,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String page,
            @RequestParam(required = false) String size,
            HttpSession session,
            Model model) {

        Map<Integer, MasterUserRole> rolesById =
                userManagementService.getRolesById();

        List<User> allUsers = userManagementService.getAllUsers();

        Map<String, Long> statusCounts = new LinkedHashMap<>();
        statusCounts.put("all", (long) allUsers.size());
        statusCounts.put("Active", allUsers.stream().filter(u -> statusCode(u) == 1).count());
        statusCounts.put("Invited", allUsers.stream().filter(u -> statusCode(u) == 3).count());
        statusCounts.put("Suspended", allUsers.stream().filter(u -> statusCode(u) == 2).count());

        List<String> roleOptions = allUsers.stream()
                .map(user -> roleName(user, rolesById))
                .filter(name -> name != null && !name.isBlank())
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
        String selectedStatus = normalizeStatusFilter(status);
        String selectedRole = validateOption(role, roleOptions);
        String selectedSort = "role".equalsIgnoreCase(sort) ? "role" : "name";
        int pageSize = PageSupport.parsePageSize(size);

        List<User> filtered = allUsers.stream()
                .filter(user -> matchesStatus(user, selectedStatus))
                .filter(user -> matchesRole(user, selectedRole, rolesById))
                .filter(user -> matchesSearch(user, searchTerm))
                .sorted(userComparator(selectedSort, rolesById))
                .collect(Collectors.toList());

        PageSupport.PageResult<User> pageResult =
                PageSupport.page(filtered, PageSupport.parsePage(page), pageSize);

        List<MasterUserRole> roles =
                new ArrayList<>(userManagementService.getActiveRoles());

        model.addAttribute("users", pageResult.items());
        model.addAttribute("lastLoginByUserId", loginAuditService.latestSuccessLoginLabels());
        model.addAttribute("rolesById", rolesById);
        model.addAttribute("roles", roles);
        model.addAttribute("roleOptions", roleOptions);
        model.addAttribute("statusCounts", statusCounts);
        model.addAttribute("searchTerm", searchTerm);
        model.addAttribute("selectedStatus", selectedStatus == null ? "" : selectedStatus);
        model.addAttribute("selectedRole", selectedRole == null ? "" : selectedRole);
        model.addAttribute("selectedSort", selectedSort);
        model.addAttribute("currentPage", pageResult.page());
        model.addAttribute("totalPages", pageResult.totalPages());
        model.addAttribute("totalRecords", pageResult.totalRecords());
        model.addAttribute("pageSize", pageResult.size());
        model.addAttribute("pageSizeOptions", PageSupport.PAGE_SIZE_OPTIONS);
        model.addAttribute(
                "factories",
                userManagementService.getActiveFactories()
        );
        model.addAttribute(
                "stations",
                userManagementService.getEnrolledStations()
        );
        model.addAttribute(
                "operatorStatuses",
                userManagementService.getActiveOperatorStatuses()
        );

        model.addAttribute(
                "userName",
                session.getAttribute("loggedInUserName")
        );

        model.addAttribute(
                "userRole",
                session.getAttribute("loggedInRoleName")
        );

        boolean editMode = editId != null;

        model.addAttribute("editMode", editMode);

        model.addAttribute(
                "showForm",
                editMode || Boolean.TRUE.equals(showForm)
        );

        if (editMode) {
            try {
                User editingUser =
                        userManagementService.getUserById(editId);

                model.addAttribute("editingUser", editingUser);

                // Keep a deactivated current role visible and selected.
                MasterUserRole currentRole =
                        rolesById.get(editingUser.getUserRole());

                if (currentRole != null
                        && roles.stream().noneMatch(r ->
                                r.getId().equals(currentRole.getId()))) {
                    roles.add(currentRole);
                }

            } catch (IllegalArgumentException exception) {

                model.addAttribute("error", exception.getMessage());
                model.addAttribute("showForm", false);
                model.addAttribute("editMode", false);
            }
        }

        return "users";
    }

    /** Safety net if SSO silent check returns here as GET. */
    @GetMapping("/user/add")
    public String addUserFormGet() {
        return "redirect:/user?showForm=true";
    }

    /** Safety net if SSO silent check returns here as GET. */
    @GetMapping("/user/operator")
    public String addOperatorFormGet() {
        return "redirect:/user?showForm=true";
    }

    @PostMapping("/user/add")
    public String addUser(
            @RequestParam String name,
            @RequestParam String emailId,
            @RequestParam String mobileNumber,
            @RequestParam Integer userRole,
            @RequestParam Short status,
            HttpServletRequest request,
            RedirectAttributes redirectAttributes) {

        try {

            userManagementService.addUser(
                    name,
                    emailId,
                    mobileNumber,
                    userRole,
                    status,
                    request.getRemoteAddr()
            );

            redirectAttributes.addFlashAttribute(
                    "success",
                    "User added successfully."
            );

            return "redirect:/user";

        } catch (IllegalArgumentException exception) {

            rejectUserForm(redirectAttributes, exception);

            return "redirect:/user?showForm=true";
        }
    }

    @PostMapping("/user/operator")
    public String addFactoryOperator(
            @RequestParam(required = false) String operatorName,
            @RequestParam(required = false) String operatorId,
            @RequestParam(required = false) String factoryId,
            @RequestParam(required = false) String station,
            @RequestParam(required = false) String operatorStatus,
            HttpServletRequest request,
            HttpSession session,
            RedirectAttributes redirectAttributes) {

        try {
            Object userId = session.getAttribute("loggedInUserId");
            Long createdBy = userId instanceof Number id ? id.longValue() : null;

            userManagementService.addFactoryOperator(
                    operatorName,
                    operatorId,
                    factoryId,
                    station,
                    operatorStatus,
                    createdBy,
                    request.getRemoteAddr()
            );

            redirectAttributes.addFlashAttribute(
                    "success",
                    "Operator added successfully."
            );

            return "redirect:/user";

        } catch (IllegalArgumentException exception) {

            redirectAttributes.addFlashAttribute("error", exception.getMessage());
            redirectAttributes.addFlashAttribute("platform", "factory");
            redirectAttributes.addFlashAttribute("operatorName", operatorName);
            redirectAttributes.addFlashAttribute("operatorId", operatorId);
            redirectAttributes.addFlashAttribute("factoryId", factoryId);
            redirectAttributes.addFlashAttribute("station", station);
            redirectAttributes.addFlashAttribute("operatorStatus", operatorStatus);

            return "redirect:/user?showForm=true";
        }
    }

    @PostMapping("/user/update")
    public String updateUser(
            @RequestParam Long id,
            @RequestParam String name,
            @RequestParam String emailId,
            @RequestParam String mobileNumber,
            @RequestParam Integer userRole,
            @RequestParam Short status,
            HttpServletRequest request,
            RedirectAttributes redirectAttributes) {

        try {

            userManagementService.updateUser(
                    id,
                    name,
                    emailId,
                    mobileNumber,
                    userRole,
                    status,
                    request.getRemoteAddr()
            );

            redirectAttributes.addFlashAttribute(
                    "success",
                    "User updated successfully."
            );

            return "redirect:/user";

        } catch (IllegalArgumentException exception) {

            rejectUserForm(redirectAttributes, exception);

            return "redirect:/user?editId=" + id;
        }
    }

    private void rejectUserForm(
            RedirectAttributes redirectAttributes,
            IllegalArgumentException exception) {

        redirectAttributes.addFlashAttribute("error", exception.getMessage());
    }

    private static short statusCode(User user) {
        return user.getStatus() == null ? (short) 0 : user.getStatus();
    }

    private static String statusLabel(User user) {
        return switch (statusCode(user)) {
            case 1 -> "Active";
            case 2 -> "Suspended";
            case 3 -> "Invited";
            default -> "Unknown";
        };
    }

    private static String normalizeStatusFilter(String status) {
        if (status == null || status.isBlank()) {
            return null;
        }
        String trimmed = status.trim();
        for (String allowed : List.of("Active", "Invited", "Suspended")) {
            if (allowed.equalsIgnoreCase(trimmed)) {
                return allowed;
            }
        }
        return null;
    }

    private static boolean matchesStatus(User user, String selectedStatus) {
        if (selectedStatus == null || selectedStatus.isBlank()) {
            return true;
        }
        return selectedStatus.equalsIgnoreCase(statusLabel(user));
    }

    private static String roleName(User user, Map<Integer, MasterUserRole> rolesById) {
        if (user.getUserRole() == null) {
            return "";
        }
        MasterUserRole role = rolesById.get(user.getUserRole());
        return role == null || role.getUserRole() == null ? "" : role.getUserRole();
    }

    private static boolean matchesRole(
            User user,
            String selectedRole,
            Map<Integer, MasterUserRole> rolesById) {
        if (selectedRole == null || selectedRole.isBlank()) {
            return true;
        }
        return selectedRole.equalsIgnoreCase(roleName(user, rolesById));
    }

    private static boolean matchesSearch(User user, String searchTerm) {
        if (searchTerm == null || searchTerm.isBlank()) {
            return true;
        }
        String needle = searchTerm.toLowerCase(Locale.ROOT);
        String mobile = user.getMobileNumber() == null ? "" : String.valueOf(user.getMobileNumber());
        return contains(user.getName(), needle)
                || contains(user.getEmailId(), needle)
                || contains(mobile, needle);
    }

    private static boolean contains(String value, String needle) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(needle);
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

    private static Comparator<User> userComparator(
            String sort,
            Map<Integer, MasterUserRole> rolesById) {
        if ("role".equals(sort)) {
            return Comparator.comparing(
                    (User user) -> roleName(user, rolesById),
                    String.CASE_INSENSITIVE_ORDER
            ).thenComparing(
                    user -> nullToEmpty(user.getName()),
                    String.CASE_INSENSITIVE_ORDER
            );
        }
        return Comparator.comparing(
                (User user) -> nullToEmpty(user.getName()),
                String.CASE_INSENSITIVE_ORDER
        );
    }

    private static String nullToEmpty(String value) {
        return value == null ? "" : value;
    }
}
