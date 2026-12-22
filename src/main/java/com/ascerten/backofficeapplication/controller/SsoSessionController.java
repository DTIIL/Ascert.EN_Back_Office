package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.config.SsoSessionAttributes;
import com.ascerten.backofficeapplication.service.LoginAuditService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

/**
 * Microsoft Entra front-channel logout and same-browser silent session checks.
 */
@Controller
public class SsoSessionController {

    private static final Logger log = LoggerFactory.getLogger(SsoSessionController.class);

    private final LoginAuditService loginAuditService;

    public SsoSessionController(LoginAuditService loginAuditService) {
        this.loginAuditService = loginAuditService;
    }

    /**
     * Azure AD Front-channel logout URL.
     * Register in Entra app registration, e.g.
     * {@code https://&lt;host&gt;/&lt;context&gt;/sso/frontchannel-logout}
     *
     * Must clear the browser session and return HTTP 200.
     */
    @GetMapping("/sso/frontchannel-logout")
    public ResponseEntity<String> frontChannelLogout(
            HttpServletRequest request,
            HttpServletResponse response) {

        clearLocalSession(request, response, "front-channel logout");
        return ResponseEntity.ok()
                .contentType(MediaType.TEXT_HTML)
                .body("<!DOCTYPE html><html><head><title>Signed out</title></head><body></body></html>");
    }

    /**
     * Starts a silent Microsoft SSO check ({@code prompt=none}) and returns
     * to {@code returnTo} when the Microsoft session is still active.
     */
    @GetMapping("/sso/session-check")
    public String sessionCheck(
            @RequestParam(value = "returnTo", required = false) String returnTo,
            HttpServletRequest request) {

        HttpSession session = request.getSession(false);
        if (session == null
                || session.getAttribute("loggedInUserId") == null
                || !SsoSessionAttributes.AUTH_METHOD_SSO.equals(
                session.getAttribute(SsoSessionAttributes.AUTH_METHOD))) {
            return "redirect:/login?error=session_expired";
        }

        String safeReturn = sanitizeReturnTo(returnTo, request.getContextPath());
        session.setAttribute(SsoSessionAttributes.SILENT_CHECK, Boolean.TRUE);
        session.setAttribute(SsoSessionAttributes.RETURN_TO, safeReturn);

        return "redirect:/oauth2/authorization/sso";
    }

    private void clearLocalSession(
            HttpServletRequest request,
            HttpServletResponse response,
            String reason) {

        HttpSession session = request.getSession(false);
        if (session != null) {
            Long loginAuditId = readLoginAuditId(session);
            if (loginAuditId != null) {
                try {
                    loginAuditService.markLoggedOut(loginAuditId);
                } catch (RuntimeException exception) {
                    log.error(
                            "SSO {} could not update login_audit id {}",
                            reason,
                            loginAuditId,
                            exception
                    );
                }
            }
        }

        new SecurityContextLogoutHandler().logout(
                request,
                response,
                SecurityContextHolder.getContext().getAuthentication()
        );
        SecurityContextHolder.clearContext();
    }

    private static Long readLoginAuditId(HttpSession session) {
        Object value = session.getAttribute(LoginAuditService.SESSION_LOGIN_AUDIT_ID);
        if (value instanceof Long id) {
            return id;
        }
        if (value instanceof Number id) {
            return id.longValue();
        }
        return null;
    }

    private static String sanitizeReturnTo(String returnTo, String contextPath) {
        if (returnTo == null || returnTo.isBlank()) {
            return "/dashboard";
        }

        String path = returnTo.trim();
        if (contextPath != null && !contextPath.isEmpty() && path.startsWith(contextPath)) {
            path = path.substring(contextPath.length());
        }
        if (!path.startsWith("/") || path.startsWith("//") || path.contains("://")) {
            return "/dashboard";
        }
        if (path.startsWith("/sso/")
                || path.startsWith("/oauth2/")
                || path.startsWith("/login/oauth2/")) {
            return "/dashboard";
        }

        // POST-only endpoints — never send the browser back here as GET.
        String pathOnly = path.contains("?") ? path.substring(0, path.indexOf('?')) : path;
        if ("/user/add".equals(pathOnly)
                || "/user/update".equals(pathOnly)
                || "/user/operator".equals(pathOnly)) {
            return "/user?showForm=true";
        }
        if (pathOnly.startsWith("/qdsdmanager/details/")
                && (pathOnly.endsWith("/suspend") || pathOnly.endsWith("/reactivate"))) {
            return pathOnly.substring(0, pathOnly.lastIndexOf('/'));
        }
        if ("/logout".equals(pathOnly)) {
            return "/dashboard";
        }

        return path;
    }
}
