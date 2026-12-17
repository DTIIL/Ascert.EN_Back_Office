package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.config.SsoSessionAttributes;
import com.ascerten.backofficeapplication.service.LoginAuditService;
import com.ascerten.backofficeapplication.service.RoleAccessService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Controller
public class UserController {

    private static final long SESSION_TIMEOUT = 60 * 60 * 1000L;

    private static final Logger log = LoggerFactory.getLogger(UserController.class);

    private final RoleAccessService roleAccessService;
    private final LoginAuditService loginAuditService;

    public UserController(
            RoleAccessService roleAccessService,
            LoginAuditService loginAuditService) {

        this.roleAccessService = roleAccessService;
        this.loginAuditService = loginAuditService;
    }

    @GetMapping("/")
    public String home(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (!isValidSession(session)) {
            return "redirect:/login";
        }

        return "redirect:" + homePath(session);
    }

    @GetMapping("/login")
    public String login(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (isValidSession(session)) {
            return "redirect:" + homePath(session);
        }

        return "login";
    }

    // Password login is discontinued. Keep the mapping so leftover posts
    // cannot create a Back Office session.
    @PostMapping("/login")
    public String passwordLoginDisabled() {
        return "redirect:/login?error=password_disabled";
    }

    @PostMapping("/logout")
    public String logout(
            HttpServletRequest request,
            HttpServletResponse response) {

        Authentication authentication =
                SecurityContextHolder.getContext().getAuthentication();

        HttpSession session = request.getSession(false);
        Long loginAuditId = readLoginAuditId(session);

        if (loginAuditId != null) {
            try {
                loginAuditService.markLoggedOut(loginAuditId);
            } catch (RuntimeException exception) {
                log.error(
                        "Logout audit update failed for login_audit id {}",
                        loginAuditId,
                        exception
                );
            }
        } else if (session != null && session.getAttribute("loggedInUserId") != null) {
            log.error("Authenticated logout has no loginAuditId. No login_audit row was updated.");
        }

        // Clear Spring Security authentication and invalidate session
        new SecurityContextLogoutHandler().logout(
                request,
                response,
                authentication
        );

        SecurityContextHolder.clearContext();

        return "redirect:/login";
    }

    @GetMapping("/access-denied")
    public String accessDenied() {
        return "access-denied";
    }

    // Check whether the user's session is valid
    private boolean isValidSession(HttpSession session) {

        if (session == null) {
            return false;
        }

        Object userId = session.getAttribute("loggedInUserId");
        Object loginTime = session.getAttribute("loginTime");
        Object authMethod = session.getAttribute("authMethod");

        if (userId == null || !(loginTime instanceof Long)
                || !SsoSessionAttributes.AUTH_METHOD_SSO.equals(authMethod)) {
            session.invalidate();
            return false;
        }

        long elapsedTime =
                System.currentTimeMillis() - (Long) loginTime;

        // Fixed expiry: one hour from login
        if (elapsedTime >= SESSION_TIMEOUT) {
            session.invalidate();
            return false;
        }

        return true;
    }

    private String homePath(HttpSession session) {

        Object roleName = session.getAttribute("loggedInRoleName");

        if (roleName instanceof String name && !name.isBlank()) {
            return roleAccessService.homePath(name);
        }

        return "/access-denied";
    }

    private Long readLoginAuditId(HttpSession session) {

        if (session == null) {
            return null;
        }

        Object value = session.getAttribute(LoginAuditService.SESSION_LOGIN_AUDIT_ID);

        if (value instanceof Long id) {
            return id;
        }

        if (value instanceof Number id) {
            return id.longValue();
        }

        return null;
    }
}
