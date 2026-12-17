package com.ascerten.backofficeapplication.config;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import org.springframework.security.oauth2.client.registration.ClientRegistrationRepository;
import org.springframework.security.oauth2.client.web.DefaultOAuth2AuthorizationRequestResolver;
import org.springframework.security.oauth2.client.web.OAuth2AuthorizationRequestResolver;
import org.springframework.security.oauth2.core.endpoint.OAuth2AuthorizationRequest;

/**
 * Adds {@code prompt=none} when the session is running a silent Microsoft SSO check.
 */
public class SilentSsoAuthorizationRequestResolver implements OAuth2AuthorizationRequestResolver {

    private final DefaultOAuth2AuthorizationRequestResolver delegate;

    public SilentSsoAuthorizationRequestResolver(
            ClientRegistrationRepository clientRegistrationRepository) {

        this.delegate = new DefaultOAuth2AuthorizationRequestResolver(
                clientRegistrationRepository,
                "/oauth2/authorization"
        );
    }

    @Override
    public OAuth2AuthorizationRequest resolve(HttpServletRequest request) {
        return withSilentPrompt(request, delegate.resolve(request));
    }

    @Override
    public OAuth2AuthorizationRequest resolve(
            HttpServletRequest request,
            String clientRegistrationId) {

        return withSilentPrompt(
                request,
                delegate.resolve(request, clientRegistrationId)
        );
    }

    private static OAuth2AuthorizationRequest withSilentPrompt(
            HttpServletRequest request,
            OAuth2AuthorizationRequest authorizationRequest) {

        if (authorizationRequest == null) {
            return null;
        }

        HttpSession session = request.getSession(false);
        if (session == null
                || !Boolean.TRUE.equals(
                session.getAttribute(SsoSessionAttributes.SILENT_CHECK))) {
            return authorizationRequest;
        }

        return OAuth2AuthorizationRequest.from(authorizationRequest)
                .additionalParameters(params -> params.put("prompt", "none"))
                .build();
    }
}
