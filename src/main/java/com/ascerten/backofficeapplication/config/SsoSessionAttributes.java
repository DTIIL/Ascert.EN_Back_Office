package com.ascerten.backofficeapplication.config;

/**
 * HTTP session keys used for Microsoft SSO session binding and silent re-checks.
 */
public final class SsoSessionAttributes {

    public static final String AUTH_METHOD = "authMethod";
    public static final String AUTH_METHOD_SSO = "MICROSOFT_SSO";

    /** True while a prompt=none revalidation is in progress. */
    public static final String SILENT_CHECK = "ssoSilentCheck";

    /** Path to return to after a successful silent SSO check. */
    public static final String RETURN_TO = "ssoReturnTo";

    /** Last time a protected request was handled for this session. */
    public static final String LAST_REQUEST_AT = "ssoLastRequestAt";

    /**
     * Set after a mutating request (POST/PUT/PATCH/DELETE) so the next GET
     * always re-validates the Microsoft session without interrupting the POST.
     */
    public static final String FORCE_CHECK_ON_NEXT_GET = "ssoForceCheckOnNextGet";

    /**
     * If the user was idle at least this long before the next request,
     * re-check that the Microsoft session is still active (same browser).
     * Short pauses while reading a page should not trigger a redirect.
     */
    public static final long IDLE_GAP_FOR_CHECK_MS = 15_000L;

    private SsoSessionAttributes() {
    }
}
