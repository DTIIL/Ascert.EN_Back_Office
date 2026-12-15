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
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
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

    public AccountPagesController(
            UserRepository userRepository,
            LoginAuditRepository loginAuditRepository,
            UserManagementService userManagementService) {
        this.userRepository = userRepository;
        this.loginAuditRepository = loginAuditRepository;
        this.userManagementService = userManagementService;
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
        return "account";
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
