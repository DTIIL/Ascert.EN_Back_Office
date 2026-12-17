package com.ascerten.backofficeapplication.config;

import com.ascerten.backofficeapplication.controller.MicrosoftSSOAuthenticationSuccessHandler;
import com.ascerten.backofficeapplication.service.LoginAuditService;

import jakarta.servlet.DispatcherType;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.client.registration.ClientRegistrationRepository;
import org.springframework.security.oauth2.client.web.OAuth2AuthorizationRequestResolver;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.AuthenticationFailureHandler;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.security.web.context.HttpSessionSecurityContextRepository;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.security.web.session.HttpSessionEventPublisher;

@Configuration
public class SecurityConfig {

    private static final Logger log = LoggerFactory.getLogger(SecurityConfig.class);

    private final MicrosoftSSOAuthenticationSuccessHandler
            microsoftSSOAuthenticationSuccessHandler;
    private final LoginAuditService loginAuditService;

    public SecurityConfig(
            MicrosoftSSOAuthenticationSuccessHandler
                    microsoftSSOAuthenticationSuccessHandler,
            LoginAuditService loginAuditService) {

        this.microsoftSSOAuthenticationSuccessHandler =
                microsoftSSOAuthenticationSuccessHandler;
        this.loginAuditService = loginAuditService;
    }

    // SecurityContext storage using HTTP session
    @Bean
    public SecurityContextRepository securityContextRepository() {

        return new HttpSessionSecurityContextRepository();
    }

    @Bean
    public HttpSessionEventPublisher httpSessionEventPublisher() {
        return new HttpSessionEventPublisher();
    }

    @Bean
    public OAuth2AuthorizationRequestResolver silentSsoAuthorizationRequestResolver(
            ClientRegistrationRepository clientRegistrationRepository) {

        return new SilentSsoAuthorizationRequestResolver(clientRegistrationRepository);
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            OAuth2AuthorizationRequestResolver silentSsoAuthorizationRequestResolver)
            throws Exception {

        http

                // Configure SecurityContext persistence
                .securityContext(context ->
                        context.securityContextRepository(
                                securityContextRepository()
                        )
                )

                // Authorization rules
                .authorizeHttpRequests(auth -> auth

                        // Allow internal JSP forwards and error dispatches
                        .dispatcherTypeMatchers(
                                DispatcherType.FORWARD,
                                DispatcherType.ERROR
                        ).permitAll()

                        // Public pages and static resources
                        .requestMatchers(
                                "/",
                                "/login",
                                "/health",
                                "/access-denied",
                                "/css/**",
                                "/js/**",
                                "/assets/**",
                                "/images/**",
                                "/favicon.ico",
                                "/error",
                                "/sso/frontchannel-logout"
                        ).permitAll()

                        // OAuth2 endpoints
                        .requestMatchers(
                                "/oauth2/**",
                                "/login/oauth2/**"
                        ).permitAll()

                        // Protect all remaining requests
                        .anyRequest().authenticated()
                )

                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint((request, response, authException) ->
                                response.sendRedirect(
                                        request.getContextPath() + "/login?error=session_expired"
                                )
                        )
                )

                // Disable default Spring login form
                .formLogin(form -> form.disable())

                // Microsoft OAuth2 login
                .oauth2Login(oauth2 -> oauth2
                        .loginPage("/login")
                        .authorizationEndpoint(authorization ->
                                authorization.authorizationRequestResolver(
                                        silentSsoAuthorizationRequestResolver
                                )
                        )
                        .successHandler(
                                microsoftSSOAuthenticationSuccessHandler
                        )
                        .failureHandler(ssoFailureHandler())
                )

                // Disable HTTP Basic
                .httpBasic(basic -> basic.disable())

                // Use our custom logout controller
                .logout(logout -> logout.disable());

        return http.build();
    }

    /**
     * When a silent {@code prompt=none} check fails (Microsoft session ended),
     * clear the Back Office session and send the user to login.
     */
    private AuthenticationFailureHandler ssoFailureHandler() {
        return (HttpServletRequest request,
                HttpServletResponse response,
                AuthenticationException exception) -> {

            HttpSession session = request.getSession(false);
            boolean silentCheck = session != null
                    && Boolean.TRUE.equals(
                    session.getAttribute(SsoSessionAttributes.SILENT_CHECK));

            if (silentCheck) {
                log.info(
                        "Microsoft SSO silent check failed; ending Back Office session. cause={}",
                        exception.getMessage()
                );
                clearSessionAfterSilentFailure(request, response, session);
                response.sendRedirect(
                        request.getContextPath() + "/login?error=sso_session_ended"
                );
                return;
            }

            log.warn("Microsoft SSO login failed: {}", exception.getMessage());
            if (session != null) {
                session.invalidate();
            }
            SecurityContextHolder.clearContext();
            response.sendRedirect(
                    request.getContextPath() + "/login?error=microsoft_failed"
            );
        };
    }

    private void clearSessionAfterSilentFailure(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session) {

        Long loginAuditId = readLoginAuditId(session);
        if (loginAuditId != null) {
            try {
                loginAuditService.markLoggedOut(loginAuditId);
            } catch (RuntimeException exception) {
                log.error(
                        "Silent SSO failure could not update login_audit id {}",
                        loginAuditId,
                        exception
                );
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
}
