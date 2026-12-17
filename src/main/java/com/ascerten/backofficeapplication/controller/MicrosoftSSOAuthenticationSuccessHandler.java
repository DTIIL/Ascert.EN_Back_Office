package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.config.SsoSessionAttributes;
import com.ascerten.backofficeapplication.entity.LoginAudit;
import com.ascerten.backofficeapplication.entity.User;
import com.ascerten.backofficeapplication.entity.MasterUserRole;
import com.ascerten.backofficeapplication.service.AuthService;
import com.ascerten.backofficeapplication.service.LoginAuditService;
import com.ascerten.backofficeapplication.service.MicrosoftSsoAuthResult;
import com.ascerten.backofficeapplication.service.RoleAccessService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.util.Optional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Component
public class MicrosoftSSOAuthenticationSuccessHandler
        implements AuthenticationSuccessHandler {

    private static final int SESSION_TIMEOUT_SECONDS = 60 * 60;

    private static final Logger log =
            LoggerFactory.getLogger(MicrosoftSSOAuthenticationSuccessHandler.class);

    private final AuthService authService;
    private final RoleAccessService roleAccessService;
    private final LoginAuditService loginAuditService;

    public MicrosoftSSOAuthenticationSuccessHandler(
            AuthService authService,
            RoleAccessService roleAccessService,
            LoginAuditService loginAuditService) {

        this.authService = authService;
        this.roleAccessService = roleAccessService;
        this.loginAuditService = loginAuditService;
    }

    @Override
    public void onAuthenticationSuccess(
            HttpServletRequest request,
            HttpServletResponse response,
            Authentication authentication) throws IOException {

        HttpSession existingSession = request.getSession(false);
        boolean silentCheck = existingSession != null
                && Boolean.TRUE.equals(
                existingSession.getAttribute(SsoSessionAttributes.SILENT_CHECK));

        // Get authenticated Microsoft user
        Object principal = authentication.getPrincipal();

        if (!(principal instanceof OidcUser oidcUser)) {
            if (silentCheck) {
                endSilentCheckAsLoggedOut(request, response);
                return;
            }
            recordFailedLogin(
                    LoginAuditService.FAILURE_SSO_REJECTED,
                    null,
                    null,
                    request
            );
            denyAccess(request, response, "sso_rejected");
            return;
        }

        // Extract Microsoft identity claims
        String emailId = oidcUser.getEmail();

        if (emailId == null || emailId.isBlank()) {
            emailId = oidcUser.getPreferredUsername();
        }

        if (emailId == null || emailId.isBlank()) {
            if (silentCheck) {
                endSilentCheckAsLoggedOut(request, response);
                return;
            }
            recordFailedLogin(
                    LoginAuditService.FAILURE_SSO_IDENTITY_MISSING,
                    null,
                    null,
                    request
            );
            denyAccess(request, response, "sso_identity_missing");
            return;
        }

        emailId = emailId.trim();

        MicrosoftSsoAuthResult authResult =
                authService.authenticateMicrosoft(emailId);

        if (!authResult.isSuccess()) {
            log.warn(
                    "Microsoft SSO rejected: {} ({})",
                    authResult.loginErrorCode(),
                    authResult.auditFailureReason()
            );
            if (silentCheck) {
                endSilentCheckAsLoggedOut(request, response);
                return;
            }
            recordFailedLogin(
                    authResult.auditFailureReason(),
                    emailId,
                    authResult.usersDetailsId(),
                    request
            );
            denyAccess(request, response, authResult.loginErrorCode());
            return;
        }

        User user = authResult.user();

        // Verify that the user has an active role (session-scoped re-check)
        Optional<MasterUserRole> activeRole =
                roleAccessService.activeRoleForSessionUser(user.getId());

        if (activeRole.isEmpty()) {
            log.warn("Microsoft SSO rejected: active role validation failed");
            if (silentCheck) {
                endSilentCheckAsLoggedOut(request, response);
                return;
            }
            recordFailedLogin(
                    LoginAuditService.FAILURE_INACTIVE,
                    emailId,
                    user.getId(),
                    request
            );
            denyAccess(request, response, "role_inactive");
            return;
        }

        String roleName = activeRole.get().getUserRole();

        // Do not invalidate the current session here.
        // Spring Security has already authenticated the Microsoft user.

        HttpSession session = request.getSession(true);

        if (silentCheck) {
            completeSilentCheck(request, response, session, user, roleName);
            return;
        }

        // Session inactivity timeout
        session.setMaxInactiveInterval(SESSION_TIMEOUT_SECONDS);

        // Fixed one-hour expiration from login time
        session.setAttribute(
                "loginTime",
                System.currentTimeMillis()
        );

        // Store logged-in user details
        session.setAttribute("loggedInUserId", user.getId());
        session.setAttribute("loggedInUserName", user.getName());
        session.setAttribute("loggedInUsername", user.getUsername());

        // Store role information
        session.setAttribute("loggedInRole", user.getUserRole());
        session.setAttribute("loggedInRoleName", roleName);

        // Maintain dashboard compatibility
        session.setAttribute("loggedInUser", user.getName());

        session.setAttribute(
                SsoSessionAttributes.AUTH_METHOD,
                SsoSessionAttributes.AUTH_METHOD_SSO
        );
        session.setAttribute(
                SsoSessionAttributes.LAST_REQUEST_AT,
                System.currentTimeMillis()
        );
        session.removeAttribute(SsoSessionAttributes.SILENT_CHECK);
        session.removeAttribute(SsoSessionAttributes.RETURN_TO);
        session.removeAttribute(SsoSessionAttributes.FORCE_CHECK_ON_NEXT_GET);

        try {
            LoginAudit loginAudit = loginAuditService.recordSuccess(
                    user.getId(),
                    LoginAuditService.AUTH_MICROSOFT_SSO,
                    request,
                    session.getId()
            );

            session.setAttribute(
                    LoginAuditService.SESSION_LOGIN_AUDIT_ID,
                    loginAudit.getId()
            );
        } catch (RuntimeException exception) {
            log.error(
                    "Microsoft SSO login audit insert failed for users_details id {}",
                    user.getId(),
                    exception
            );
            rejectSignIn(request, response);
            return;
        }

        // Redirect to role-based home page
        String homePath = roleAccessService.homePath(roleName);

        response.sendRedirect(request.getContextPath() + homePath);
    }

    private void completeSilentCheck(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            User user,
            String roleName) throws IOException {

        Object returnTo = session.getAttribute(SsoSessionAttributes.RETURN_TO);
        session.removeAttribute(SsoSessionAttributes.SILENT_CHECK);
        session.removeAttribute(SsoSessionAttributes.RETURN_TO);

        // Keep existing loginTime / audit id; refresh identity fields.
        session.setAttribute("loggedInUserId", user.getId());
        session.setAttribute("loggedInUserName", user.getName());
        session.setAttribute("loggedInUsername", user.getUsername());
        session.setAttribute("loggedInRole", user.getUserRole());
        session.setAttribute("loggedInRoleName", roleName);
        session.setAttribute("loggedInUser", user.getName());
        session.setAttribute(
                SsoSessionAttributes.AUTH_METHOD,
                SsoSessionAttributes.AUTH_METHOD_SSO
        );
        session.setAttribute(
                SsoSessionAttributes.LAST_REQUEST_AT,
                System.currentTimeMillis()
        );
        session.removeAttribute(SsoSessionAttributes.FORCE_CHECK_ON_NEXT_GET);

        String path = returnTo instanceof String value && !value.isBlank()
                ? value
                : roleAccessService.homePath(roleName);

        response.sendRedirect(request.getContextPath() + path);
    }

    private void endSilentCheckAsLoggedOut(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        HttpSession session = request.getSession(false);
        if (session != null) {
            Long loginAuditId = readLoginAuditId(session);
            if (loginAuditId != null) {
                try {
                    loginAuditService.markLoggedOut(loginAuditId);
                } catch (RuntimeException exception) {
                    log.error(
                            "Silent SSO end could not update login_audit id {}",
                            loginAuditId,
                            exception
                    );
                }
            }
            session.invalidate();
        }

        SecurityContextHolder.clearContext();
        response.sendRedirect(
                request.getContextPath() + "/login?error=sso_session_ended"
        );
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

    // Reject Microsoft users who are not authorized for this back-office
    private void denyAccess(
            HttpServletRequest request,
            HttpServletResponse response,
            String errorCode) throws IOException {

        // Clear Spring Security authentication
        SecurityContextHolder.clearContext();

        // Invalidate any existing session
        HttpSession session = request.getSession(false);

        if (session != null) {
            session.invalidate();
        }

        String code = (errorCode == null || errorCode.isBlank())
                ? "sso_rejected"
                : errorCode;

        response.sendRedirect(
                request.getContextPath() + "/login?error=" + code
        );
    }

    private void recordFailedLogin(
            String failureReason,
            String emailId,
            Long usersDetailsId,
            HttpServletRequest request) {

        try {
            loginAuditService.recordFailure(
                    LoginAuditService.AUTH_MICROSOFT_SSO,
                    failureReason,
                    emailId,
                    usersDetailsId,
                    request
            );
        } catch (RuntimeException exception) {
            log.error(
                    "Failed Microsoft SSO login was not written to login_audit. reason={}",
                    failureReason,
                    exception
            );
        }
    }

    // The Microsoft user was accepted, but the audit row could not be stored.
    private void rejectSignIn(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        SecurityContextHolder.clearContext();

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.invalidate();
        }

        response.sendRedirect(
                request.getContextPath() + "/login?error=sign_in_failed"
        );
    }
}
