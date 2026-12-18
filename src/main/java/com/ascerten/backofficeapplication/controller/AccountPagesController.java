package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.entity.User;
import com.ascerten.backofficeapplication.enums.SubscriberStatus;
import com.ascerten.backofficeapplication.repository.LoginAuditRepository;
import com.ascerten.backofficeapplication.repository.UserRepository;
import com.ascerten.backofficeapplication.service.LoginAuditService;
import com.ascerten.backofficeapplication.service.UserManagementService;
import com.ascerten.backofficeapplication.util.PiiMasking;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.Duration;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

@Controller
public class AccountPagesController {

    private static final String ORGANISATION = "Ascert.en (DTII)";

    private static final ZoneId ZONE = ZoneId.of("Asia/Kolkata");

    private static final DateTimeFormatter MEMBER_SINCE =
            DateTimeFormatter.ofPattern("dd MMM yyyy", Locale.ENGLISH);

    private static final DateTimeFormatter LAST_LOGIN =
            DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a", Locale.ENGLISH);

    private final UserRepository userRepository;
    private final LoginAuditRepository loginAuditRepository;
    private final UserManagementService userManagementService;
    private final LoginAuditService loginAuditService;

    public AccountPagesController(
            UserRepository userRepository,
            LoginAuditRepository loginAuditRepository,
            UserManagementService userManagementService,
            LoginAuditService loginAuditService) {
        this.userRepository = userRepository;
        this.loginAuditRepository = loginAuditRepository;
        this.userManagementService = userManagementService;
        this.loginAuditService = loginAuditService;
    }

    @GetMapping("/profile")
    public String profile(
            HttpSession session,
            Model model,
            @RequestParam(defaultValue = "false") boolean edit) {
        User user = currentUser(session);
        if (user == null) {
            return "redirect:/login";
        }

        addSessionUser(model, session);
        fillProfile(model, session, user);
        if (edit) {
            model.addAttribute("profileFormOpen", true);
        }
        return "profile";
    }

    @PostMapping("/profile")
    public String updateProfile(
            HttpSession session,
            HttpServletRequest request,
            @RequestParam String name,
            @RequestParam String mobileNumber,
            RedirectAttributes redirectAttributes) {

        User user = currentUser(session);
        if (user == null) {
            return "redirect:/login";
        }

        try {
            userManagementService.updateOwnProfile(
                    user.getId(),
                    name,
                    mobileNumber,
                    request.getRemoteAddr());
            session.setAttribute("loggedInUserName", name.trim());
            redirectAttributes.addFlashAttribute("profileSaved", "Profile updated.");
            return "redirect:/profile";
        } catch (IllegalArgumentException exception) {
            String message = exception.getMessage() == null ? "" : exception.getMessage();
            if (message.toLowerCase(Locale.ROOT).contains("mobile")) {
                redirectAttributes.addFlashAttribute("fieldErrors", Map.of("mobile", message));
            } else {
                redirectAttributes.addFlashAttribute("fieldErrors", Map.of("name", message));
            }
            redirectAttributes.addFlashAttribute("enteredName", name == null ? "" : name);
            redirectAttributes.addFlashAttribute("enteredMobile", mobileNumber == null ? "" : mobileNumber);
            return "redirect:/profile?edit=true";
        }
    }

    @GetMapping("/account")
    public String account(HttpSession session, Model model) {
        User user = currentUser(session);
        if (user == null) {
            return "redirect:/login";
        }

        addSessionUser(model, session);
        model.addAttribute("accountEmail", PiiMasking.email(user.getEmailId()));
        Long currentAuditId = readId(session.getAttribute(LoginAuditService.SESSION_LOGIN_AUDIT_ID));
        List<AccountSessionRow> sessions = accountSessions(user.getId(), currentAuditId);
        model.addAttribute("accountSessions", sessions);
        model.addAttribute("accountHasOtherSessions", sessions.stream().anyMatch(row -> !row.current()));
        return "account";
    }

    @PostMapping("/account/sessions/{id}/sign-out")
    public String signOutSession(HttpSession session, @PathVariable Long id) {
        User user = currentUser(session);
        if (user == null) {
            return "redirect:/login";
        }
        Long currentAuditId = readId(session.getAttribute(LoginAuditService.SESSION_LOGIN_AUDIT_ID));
        if (id != null && id.equals(currentAuditId)) {
            return "redirect:/account";
        }
        try {
            loginAuditService.signOutOwnedSession(user.getId(), id);
        } catch (RuntimeException ignored) {
            return "redirect:/account";
        }
        return "redirect:/account";
    }

    @PostMapping("/account/sessions/sign-out-others")
    public String signOutOtherSessions(HttpSession session) {
        User user = currentUser(session);
        if (user == null) {
            return "redirect:/login";
        }
        Long currentAuditId = readId(session.getAttribute(LoginAuditService.SESSION_LOGIN_AUDIT_ID));
        loginAuditService.signOutOtherSessions(user.getId(), currentAuditId);
        return "redirect:/account";
    }

    private void addSessionUser(Model model, HttpSession session) {
        model.addAttribute("userName", session.getAttribute("loggedInUserName"));
        model.addAttribute("userRole", session.getAttribute("loggedInRoleName"));
    }

    private void fillProfile(Model model, HttpSession session, User user) {
        model.addAttribute("profileName", user.getName());
        model.addAttribute("profileInitials", initials(user.getName()));
        // Display values are masked; edit form still uses full email / mobile digits.
        model.addAttribute("profileEmail", PiiMasking.email(user.getEmailId()));
        model.addAttribute("profileEmailFull", user.getEmailId());
        model.addAttribute("profileMobile", PiiMasking.mobile(mobileText(user.getMobileNumber())));
        model.addAttribute("profileMobileDigits", mobileDigits(user.getMobileNumber()));
        model.addAttribute("profileRole", session.getAttribute("loggedInRoleName"));
        model.addAttribute("profileOrganisation", ORGANISATION);
        model.addAttribute("profileStatus", statusLabel(user.getStatus()));
        model.addAttribute("profileStatusTone", statusTone(user.getStatus()));
        model.addAttribute("profileMemberSince", formatWhen(user.getCreatedDate(), MEMBER_SINCE));
        model.addAttribute("profileLastLogin", lastLogin(user.getId()));
    }

    private static String mobileDigits(Long mobileNumber) {
        if (mobileNumber == null) {
            return "";
        }
        String digits = String.valueOf(mobileNumber);
        if (digits.startsWith("91") && digits.length() == 12) {
            return digits.substring(2);
        }
        return digits;
    }

    private User currentUser(HttpSession session) {
        Long userId = readId(session.getAttribute("loggedInUserId"));
        if (userId == null) {
            return null;
        }
        Optional<User> user = userRepository.findById(userId);
        return user.orElse(null);
    }

    private static String mobileText(Long mobileNumber) {
        if (mobileNumber == null) {
            return "";
        }
        String digits = String.valueOf(mobileNumber);
        if (digits.length() == 10) {
            return "+91 " + digits.substring(0, 5) + " " + digits.substring(5);
        }
        return digits;
    }

    private String lastLogin(Long userId) {
        return loginAuditRepository
                .findFirstByUsersDetailsIdAndLoginResultOrderByLoginAtDesc(
                        userId,
                        LoginAuditService.RESULT_SUCCESS)
                .map(row -> formatWhen(row.getLoginAt(), LAST_LOGIN))
                .orElse("");
    }

    private static String formatWhen(OffsetDateTime value, DateTimeFormatter formatter) {
        if (value == null) {
            return "";
        }
        return formatter.format(value.atZoneSameInstant(ZONE));
    }

    private static String initials(String name) {
        if (name == null || name.isBlank()) {
            return "?";
        }
        String[] parts = name.trim().split("\\s+");
        if (parts.length == 1) {
            return parts[0].substring(0, 1).toUpperCase(Locale.ENGLISH);
        }
        String first = parts[0].substring(0, 1);
        String last = parts[parts.length - 1].substring(0, 1);
        return (first + last).toUpperCase(Locale.ENGLISH);
    }

    private static String statusLabel(Short status) {
        if (status == null) {
            return "";
        }
        for (SubscriberStatus value : SubscriberStatus.values()) {
            if (value.getCode() == status) {
                return value.getDescription();
            }
        }
        return "";
    }

    private static String statusTone(Short status) {
        if (status == null) {
            return "unknown";
        }
        if (status == SubscriberStatus.ACTIVE.getCode()) {
            return "active";
        }
        if (status == SubscriberStatus.INACTIVE.getCode()) {
            return "inactive";
        }
        if (status == SubscriberStatus.PENDING.getCode()) {
            return "pending";
        }
        return "unknown";
    }

    private List<AccountSessionRow> accountSessions(Long userId, Long currentAuditId) {
        List<AccountSessionRow> rows = new ArrayList<>();
        boolean sawCurrent = false;
        OffsetDateTime now = OffsetDateTime.now();
        for (var audit : loginAuditService.activeSessions(userId)) {
            boolean current = audit.getId() != null && audit.getId().equals(currentAuditId);
            if (current) {
                sawCurrent = true;
            }
            rows.add(new AccountSessionRow(
                    audit.getId(),
                    sessionTitle(audit.getBrowserName(), audit.getOsName(), current),
                    sessionDetail(audit.getClientIp(), current, audit.getLoginAt(), now),
                    current));
        }
        if (!sawCurrent) {
            rows.add(0, new AccountSessionRow(null, "This browser", "This device", true));
        }
        rows.sort((left, right) -> Boolean.compare(right.current(), left.current()));
        return rows;
    }

    private static String sessionTitle(String browser, String os, boolean current) {
        String browserName = blank(browser);
        String osName = blank(os);
        if (browserName != null && osName != null) {
            return browserName + " on " + osName;
        }
        if (browserName != null) {
            return browserName;
        }
        return current ? "This browser" : "Signed-in browser";
    }

    private static String sessionDetail(String ip, boolean current, OffsetDateTime loginAt, OffsetDateTime now) {
        String place = blank(ip);
        String when = current ? "This device" : "active " + ago(loginAt, now);
        if (place == null) {
            return when;
        }
        return place + " · " + when;
    }

    private static String ago(OffsetDateTime loginAt, OffsetDateTime now) {
        if (loginAt == null) {
            return "recently";
        }
        Duration duration = Duration.between(loginAt, now);
        long minutes = Math.max(0, duration.toMinutes());
        if (minutes < 1) {
            return "just now";
        }
        if (minutes < 60) {
            return minutes == 1 ? "1 minute ago" : minutes + " minutes ago";
        }
        long hours = duration.toHours();
        if (hours < 24) {
            return hours == 1 ? "1 hour ago" : hours + " hours ago";
        }
        long days = duration.toDays();
        return days == 1 ? "1 day ago" : days + " days ago";
    }

    private static String blank(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        return value.trim();
    }

    public record AccountSessionRow(Long id, String title, String detail, boolean current) {
    }

    private static Long readId(Object value) {
        if (value instanceof Long id) {
            return id;
        }
        if (value instanceof Number number) {
            return number.longValue();
        }
        return null;
    }
}
