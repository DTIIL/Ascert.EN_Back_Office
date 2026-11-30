package com.ascerten.backofficeapplication.controller;

import com.ascerten.backofficeapplication.entity.LoginAudit;
import com.ascerten.backofficeapplication.entity.MasterUserRole;
import com.ascerten.backofficeapplication.service.AuthService;
import com.ascerten.backofficeapplication.service.LoginAuditService;
import com.ascerten.backofficeapplication.service.RoleAccessService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.List;
import java.util.Optional;
import java.util.regex.Pattern;

@Controller
public class UserController {

    private static final long SESSION_TIMEOUT = 60 * 60 * 1000L;

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    private static final Logger log = LoggerFactory.getLogger(UserController.class);

    private final AuthService authService;
    private final RoleAccessService roleAccessService;
    private final SecurityContextRepository securityContextRepository;
    private final LoginAuditService loginAuditService;

    public UserController(
            AuthService authService,
            RoleAccessService roleAccessService,
            SecurityContextRepository securityContextRepository,
            LoginAuditService loginAuditService) {

        this.authService = authService;
        this.roleAccessService = roleAccessService;
        this.securityContextRepository = securityContextRepository;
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

    @PostMapping("/login")
    public String doLogin(
            @RequestParam(required = false) String emailId,
            @RequestParam(required = false) String password,
            HttpServletRequest request,
            HttpServletResponse response,
            RedirectAttributes redirectAttributes) {

        boolean hasError = false;

        // Validate email
        if (emailId == null || emailId.trim().isEmpty()) {

            redirectAttributes.addFlashAttribute(
                    "emailError",
                    "Please enter your email address."
            );

            hasError = true;

        } else if (!EMAIL_PATTERN.matcher(emailId.trim()).matches()) {

            redirectAttributes.addFlashAttribute(
                    "emailError",
                    "Please enter a valid email address."
            );

            hasError = true;
        }

        // Validate password
        if (password == null || password.trim().isEmpty()) {

            redirectAttributes.addFlashAttribute(
                    "passwordError",
                    "Please enter your password."
            );

            hasError = true;
        }

        // Return to login if validation fails
        if (hasError) {

            if (emailId != null) {
                redirectAttributes.addFlashAttribute(
                        "enteredEmail",
                        emailId.trim()
                );
            }

            recordFailedLogin(
                    LoginAuditService.AUTH_PASSWORD,
                    LoginAuditService.FAILURE_VALIDATION,
                    emailId,
                    null,
                    request
            );

            return "redirect:/login";
        }

        String trimmedEmail = emailId.trim();

        return authService.authenticate(trimmedEmail, password)

                .map(user -> {

                    // Verify that the user has an active role
                    Optional<MasterUserRole> activeRole =
                            roleAccessService.activeRoleForSessionUser(
                                    user.getId()
                            );

                    if (activeRole.isEmpty()) {

                        redirectAttributes.addFlashAttribute(
                                "loginError",
                                "Your account or assigned role is inactive."
                        );

                        redirectAttributes.addFlashAttribute(
                                "enteredEmail",
                                trimmedEmail
                        );

                        recordFailedLogin(
                                LoginAuditService.AUTH_PASSWORD,
                                LoginAuditService.FAILURE_INACTIVE,
                                trimmedEmail,
                                user.getId(),
                                request
                        );

                        return "redirect:/login";
                    }

                    String roleName = activeRole.get().getUserRole();

                    // Invalidate previous session
                    HttpSession oldSession = request.getSession(false);

                    if (oldSession != null) {
                        oldSession.invalidate();
                    }

                    // Clear previous SecurityContext
                    SecurityContextHolder.clearContext();

                    // Create a fresh session
                    HttpSession session = request.getSession(true);

                    // Inactivity timeout (60 minutes)
                    session.setMaxInactiveInterval(60 * 60);

                    // Fixed one-hour expiry from login time
                    session.setAttribute(
                            "loginTime",
                            System.currentTimeMillis()
                    );

                    // Store user details in session
                    session.setAttribute("loggedInUserId", user.getId());
                    session.setAttribute("loggedInUserName", user.getName());
                    session.setAttribute("loggedInUsername", user.getUsername());

                    // Store role details
                    session.setAttribute("loggedInRole", user.getUserRole());
                    session.setAttribute("loggedInRoleName", roleName);

                    // Maintain dashboard compatibility
                    session.setAttribute("loggedInUser", user.getName());

                    // Create Spring Security Authentication
                    Authentication authentication =
                            new UsernamePasswordAuthenticationToken(
                                    user.getUsername(),
                                    null,
                                    List.of(
                                            new SimpleGrantedAuthority(
                                                    "ROLE_" + roleName
                                            )
                                    )
                            );

                    // Create SecurityContext
                    SecurityContext securityContext =
                            SecurityContextHolder.createEmptyContext();

                    securityContext.setAuthentication(authentication);

                    SecurityContextHolder.setContext(securityContext);

                    // Save SecurityContext so it persists across requests
                    securityContextRepository.saveContext(
                            securityContext,
                            request,
                            response
                    );

                    try {
                        LoginAudit loginAudit = loginAuditService.recordSuccess(
                                user.getId(),
                                LoginAuditService.AUTH_PASSWORD,
                                request,
                                session.getId()
                        );

                        session.setAttribute(
                                LoginAuditService.SESSION_LOGIN_AUDIT_ID,
                                loginAudit.getId()
                        );
                    } catch (RuntimeException exception) {
                        log.error(
                                "Password login audit insert failed for users_details id {}",
                                user.getId(),
                                exception
                        );

                        SecurityContextHolder.clearContext();
                        session.invalidate();

                        redirectAttributes.addFlashAttribute(
                                "loginError",
                                "Sign-in could not be completed. Please try again."
                        );

                        redirectAttributes.addFlashAttribute(
                                "enteredEmail",
                                trimmedEmail
                        );

                        return "redirect:/login";
                    }

                    // Redirect according to user's role
                    return "redirect:" + homePath(session);
                })

                .orElseGet(() -> {

                    recordFailedLogin(
                            LoginAuditService.AUTH_PASSWORD,
                            LoginAuditService.FAILURE_AUTHENTICATION,
                            trimmedEmail,
                            null,
                            request
                    );

                    redirectAttributes.addFlashAttribute(
                            "loginError",
                            "Invalid email address or password."
                    );

                    redirectAttributes.addFlashAttribute(
                            "enteredEmail",
                            trimmedEmail
                    );

                    return "redirect:/login";
                });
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

        if (userId == null || !(loginTime instanceof Long)) {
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

    private void recordFailedLogin(
            String authMethod,
            String failureReason,
            String emailId,
            Long usersDetailsId,
            HttpServletRequest request) {

        try {
            loginAuditService.recordFailure(
                    authMethod,
                    failureReason,
                    emailId,
                    usersDetailsId,
                    request
            );
        } catch (RuntimeException exception) {
            log.error(
                    "Failed login was not written to login_audit. reason={}",
                    failureReason,
                    exception
            );
        }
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