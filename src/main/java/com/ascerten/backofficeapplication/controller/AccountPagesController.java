package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.entity.LoginAudit;
import com.ascerten.backofficeapplication.entity.User;
import com.ascerten.backofficeapplication.repository.LoginAuditRepository;
import com.ascerten.backofficeapplication.repository.UserRepository;
import com.ascerten.backofficeapplication.service.LoginAuditService;

import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

@Controller
public class AccountPagesController {

    private static final ZoneId ZONE = ZoneId.of("Asia/Kolkata");

    private static final DateTimeFormatter SIGNED_IN =
            DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a", Locale.ENGLISH);

    private final UserRepository userRepository;
    private final LoginAuditRepository loginAuditRepository;

    public AccountPagesController(
            UserRepository userRepository,
            LoginAuditRepository loginAuditRepository) {
        this.userRepository = userRepository;
        this.loginAuditRepository = loginAuditRepository;
    }

    @GetMapping("/profile")
    public String profile(HttpSession session, Model model) {
        User user = currentUser(session);
        if (user == null) {
            return "redirect:/login";
        }

        addSessionUser(model, session);
        model.addAttribute("profileName", user.getName());
        model.addAttribute("profileEmail", user.getEmailId());
        model.addAttribute("profileMobile", mobileText(user.getMobileNumber()));
        model.addAttribute("profileRole", session.getAttribute("loggedInRoleName"));
        return "profile";
    }

    @GetMapping("/account")
    public String account(HttpSession session, Model model) {
        User user = currentUser(session);
        if (user == null) {
            return "redirect:/login";
        }

        addSessionUser(model, session);
        model.addAttribute("accountEmail", user.getEmailId());
        model.addAttribute("signIns", signIns(user.getId(), readId(session.getAttribute(
                LoginAuditService.SESSION_LOGIN_AUDIT_ID))));
        return "account";
    }

    private void addSessionUser(Model model, HttpSession session) {
        model.addAttribute("userName", session.getAttribute("loggedInUserName"));
        model.addAttribute("userRole", session.getAttribute("loggedInRoleName"));
    }

    private User currentUser(HttpSession session) {
        Long userId = readId(session.getAttribute("loggedInUserId"));
        if (userId == null) {
            return null;
        }
        Optional<User> user = userRepository.findById(userId);
        return user.orElse(null);
    }

    private List<Map<String, String>> signIns(Long userId, Long currentAuditId) {
        List<LoginAudit> rows = loginAuditRepository
                .findTop20ByUsersDetailsIdAndLoginResultOrderByLoginAtDesc(
                        userId,
                        LoginAuditService.RESULT_SUCCESS);
        List<Map<String, String>> signIns = new ArrayList<>();
        for (LoginAudit row : rows) {
            Map<String, String> item = new LinkedHashMap<>();
            boolean current = currentAuditId != null && currentAuditId.equals(row.getId());
            item.put("title", current ? "This browser" : browserTitle(row));
            item.put("detail", signInDetail(row));
            item.put("status", row.getSessionStatus() == null ? "" : row.getSessionStatus());
            signIns.add(item);
        }
        return signIns;
    }

    private static String browserTitle(LoginAudit row) {
        String browser = join(row.getBrowserName(), row.getBrowserVersion());
        String os = join(row.getOsName(), row.getOsVersion());
        if (browser.isEmpty() && os.isEmpty()) {
            return "Unknown browser";
        }
        if (os.isEmpty()) {
            return browser;
        }
        if (browser.isEmpty()) {
            return os;
        }
        return browser + " on " + os;
    }

    private static String signInDetail(LoginAudit row) {
        String when = row.getLoginAt() == null
                ? ""
                : SIGNED_IN.format(row.getLoginAt().atZoneSameInstant(ZONE));
        String status = row.getSessionStatus() == null ? "" : row.getSessionStatus();
        if (when.isEmpty()) {
            return status;
        }
        if (status.isEmpty()) {
            return "Signed in " + when;
        }
        return status + " · Signed in " + when;
    }

    private static String join(String left, String right) {
        String first = left == null ? "" : left.trim();
        String second = right == null ? "" : right.trim();
        if (first.isEmpty()) {
            return second;
        }
        if (second.isEmpty()) {
            return first;
        }
        return first + " " + second;
    }

    private static String mobileText(Long mobileNumber) {
        if (mobileNumber == null) {
            return "";
        }
        String digits = String.valueOf(mobileNumber);
        if (digits.length() == 10) {
            return digits.substring(0, 5) + " " + digits.substring(5);
        }
        return digits;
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
