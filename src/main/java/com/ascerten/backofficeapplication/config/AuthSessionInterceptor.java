package com.ascerten.backofficeapplication.config;

import com.ascerten.backofficeapplication.entity.MasterUserRole;
import com.ascerten.backofficeapplication.service.RoleAccessService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Optional;

@Component
public class AuthSessionInterceptor implements HandlerInterceptor {

    private final RoleAccessService roleAccessService;

    public AuthSessionInterceptor(RoleAccessService roleAccessService) {
        this.roleAccessService = roleAccessService;
    }

    @Override
    public boolean preHandle(
            HttpServletRequest request,
            HttpServletResponse response,
            Object handler) throws Exception {

        String path = request.getRequestURI()
                .substring(request.getContextPath().length());

        // Allow public pages.
        if ("/login".equals(path)
                || "/".equals(path)
                || "/access-denied".equals(path)
                || "/sso/frontchannel-logout".equals(path)
                || "/sso/session-check".equals(path)) {
            return true;
        }

        // Get existing session without creating a new one.
        HttpSession session = request.getSession(false);

        // Check whether session exists.
        if (session == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login?error=session_expired"
            );
            return false;
        }

        // Check logged-in user ID.
        Long userId = readUserId(
                session.getAttribute("loggedInUserId")
        );

        if (userId == null) {
            session.invalidate();
            response.sendRedirect(
                    request.getContextPath() + "/login?error=session_expired"
            );
            return false;
        }

        if (!SsoSessionAttributes.AUTH_METHOD_SSO.equals(
                session.getAttribute(SsoSessionAttributes.AUTH_METHOD))) {
            session.invalidate();
            response.sendRedirect(
                    request.getContextPath() + "/login?error=sso_required"
            );
            return false;
        }

        // Fixed one-hour expiry from login time.
        Object loginTime = session.getAttribute("loginTime");

        if (!(loginTime instanceof Long)
                || System.currentTimeMillis() - (Long) loginTime
                >= 60 * 60 * 1000L) {

            session.invalidate();
            response.sendRedirect(
                    request.getContextPath() + "/login?error=session_expired"
            );
            return false;
        }

        String method = request.getMethod();

        // Mutating requests are never interrupted by silent SSO (forms must work).
        // Mark the session so the next GET always re-checks Microsoft.
        if (isMutatingMethod(method)
                && SsoSessionAttributes.AUTH_METHOD_SSO.equals(
                session.getAttribute(SsoSessionAttributes.AUTH_METHOD))) {
            session.setAttribute(
                    SsoSessionAttributes.FORCE_CHECK_ON_NEXT_GET,
                    Boolean.TRUE
            );
        }

        // Same-browser Microsoft SSO: after idle gap, or after a POST, re-check
        // on GET before serving the page. Skip for XHR/fetch so live search
        // can refresh the table without an OAuth round-trip stealing focus.
        if (!isAjaxRequest(request) && requiresSilentSsoCheck(session, path, method)) {
            session.removeAttribute(SsoSessionAttributes.FORCE_CHECK_ON_NEXT_GET);
            String returnTo = path;
            String query = request.getQueryString();
            if (query != null && !query.isBlank()) {
                returnTo = path + "?" + query;
            }
            String encoded = URLEncoder.encode(returnTo, StandardCharsets.UTF_8);
            response.sendRedirect(
                    request.getContextPath() + "/sso/session-check?returnTo=" + encoded
            );
            return false;
        }

        session.setAttribute(
                SsoSessionAttributes.LAST_REQUEST_AT,
                System.currentTimeMillis()
        );

        // Check whether the user and assigned role are active.
        Optional<MasterUserRole> role =
                roleAccessService.activeRoleForSessionUser(userId);

        if (role.isEmpty()) {
            session.invalidate();
            response.sendRedirect(
                    request.getContextPath() + "/login?error=role_inactive"
            );
            return false;
        }

        String roleName = role.get().getUserRole();

        // Set sidebar permissions based on the logged-in user's role.
        request.setAttribute(
                "canDashboard",
                roleAccessService.allows(roleName, AppModule.DASHBOARD)
        );

        request.setAttribute(
                "canQdsd",
                roleAccessService.allows(roleName, AppModule.QDSD_MANAGER)
        );

        request.setAttribute(
                "canFactory",
                roleAccessService.allows(roleName, AppModule.FACTORY_PROVISIONING)
        );

        request.setAttribute(
                "canUsers",
                roleAccessService.allows(roleName, AppModule.USERS)
        );

        request.setAttribute(
                "canReports",
                roleAccessService.allows(roleName, AppModule.REPORTS)
        );

        request.setAttribute(
                "canSettings",
                roleAccessService.allows(roleName, AppModule.SETTINGS)
        );

        // Set the active sidebar module.
        String activeModule = roleAccessService.moduleForPath(path)
                .map(Enum::name)
                .orElse("");

        request.setAttribute("activeModule", activeModule);

        // Update role details in session from the database.
        session.setAttribute("loggedInRole", role.get().getId());
        session.setAttribute("loggedInRoleName", roleName);

        // Check whether the requested URL belongs to a known module.
        Optional<AppModule> module =
                roleAccessService.moduleForPath(path);

        // Allow only explicitly recognized module URLs.
        // Unknown URLs are denied by default.
        boolean personalPage = "/profile".equals(path)
                || path.startsWith("/profile/")
                || "/account".equals(path)
                || path.startsWith("/account/");

        if (module.isEmpty() && !"/logout".equals(path) && !personalPage) {

            response.sendRedirect(
                    request.getContextPath() + "/access-denied"
            );

            return false;
        }

        // Check whether the user has permission for the requested module.
        if (module.isPresent()
                && !roleAccessService.allows(roleName, module.get())) {

            response.sendRedirect(
                    request.getContextPath() + "/access-denied"
            );

            return false;
        }

        return true;
    }

    private Long readUserId(Object value) {

        if (value instanceof Long id) {
            return id;
        }

        if (value instanceof Number id) {
            return id.longValue();
        }

        return null;
    }

    private static boolean isMutatingMethod(String method) {
        if (method == null) {
            return false;
        }
        return "POST".equalsIgnoreCase(method)
                || "PUT".equalsIgnoreCase(method)
                || "PATCH".equalsIgnoreCase(method)
                || "DELETE".equalsIgnoreCase(method);
    }

    private static boolean isAjaxRequest(HttpServletRequest request) {
        String requestedWith = request.getHeader("X-Requested-With");
        return requestedWith != null && "XMLHttpRequest".equalsIgnoreCase(requestedWith.trim());
    }

    private static boolean requiresSilentSsoCheck(
            HttpSession session,
            String path,
            String method) {

        if (method == null || !"GET".equalsIgnoreCase(method)) {
            return false;
        }
        if (!SsoSessionAttributes.AUTH_METHOD_SSO.equals(
                session.getAttribute(SsoSessionAttributes.AUTH_METHOD))) {
            return false;
        }
        if (Boolean.TRUE.equals(session.getAttribute(SsoSessionAttributes.SILENT_CHECK))) {
            return false;
        }
        if (path.startsWith("/oauth2/") || path.startsWith("/login/oauth2/")) {
            return false;
        }

        if (Boolean.TRUE.equals(
                session.getAttribute(SsoSessionAttributes.FORCE_CHECK_ON_NEXT_GET))) {
            return true;
        }

        Object lastRequestAt = session.getAttribute(SsoSessionAttributes.LAST_REQUEST_AT);
        if (!(lastRequestAt instanceof Long lastAt)) {
            return false;
        }

        long idleMs = System.currentTimeMillis() - lastAt;
        return idleMs >= SsoSessionAttributes.IDLE_GAP_FOR_CHECK_MS;
    }
}
