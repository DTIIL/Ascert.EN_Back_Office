package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.dto.ClientDevice;
import com.ascerten.backofficeapplication.entity.LoginAudit;
import com.ascerten.backofficeapplication.repository.LoginAuditRepository;
import com.ascerten.backofficeapplication.repository.UserRepository;

import jakarta.servlet.http.HttpServletRequest;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
public class LoginAuditService {

    public static final String AUTH_PASSWORD = "PASSWORD";

    public static final String AUTH_MICROSOFT_SSO = "MICROSOFT_SSO";

    public static final String RESULT_SUCCESS = "SUCCESS";

    public static final String RESULT_FAILURE = "FAILURE";

    public static final String STATUS_ACTIVE = "ACTIVE";

    public static final String STATUS_LOGGED_OUT = "LOGGED_OUT";

    public static final String FAILURE_VALIDATION = "VALIDATION_FAILED";

    public static final String FAILURE_AUTHENTICATION = "AUTHENTICATION_FAILED";

    public static final String FAILURE_INACTIVE = "INACTIVE_ACCOUNT_OR_ROLE";

    public static final String FAILURE_SSO_IDENTITY_MISSING = "SSO_IDENTITY_MISSING";

    public static final String FAILURE_SSO_REJECTED = "SSO_REJECTED";

    public static final String FAILURE_NOT_REGISTERED = "NOT_REGISTERED";

    public static final String FAILURE_PENDING = "ACCOUNT_PENDING";

    public static final String FAILURE_UNSUPPORTED_ROLE = "UNSUPPORTED_ROLE";

    public static final String SESSION_LOGIN_AUDIT_ID = "loginAuditId";

    private static final Duration SESSION_LIFETIME = Duration.ofHours(1);

    private static final int SESSION_ID_MAX_LENGTH = 128;

    private static final ZoneId INDIA = ZoneId.of("Asia/Kolkata");

    private static final DateTimeFormatter LAST_LOGIN =
            DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a", Locale.ENGLISH);

    private static final Set<String> AUTH_METHODS = Set.of(
            AUTH_PASSWORD,
            AUTH_MICROSOFT_SSO
    );

    private static final Set<String> FAILURE_REASONS = Set.of(
            FAILURE_VALIDATION,
            FAILURE_AUTHENTICATION,
            FAILURE_INACTIVE,
            FAILURE_SSO_IDENTITY_MISSING,
            FAILURE_SSO_REJECTED,
            FAILURE_NOT_REGISTERED,
            FAILURE_PENDING,
            FAILURE_UNSUPPORTED_ROLE
    );

    private static final Logger log = LoggerFactory.getLogger(LoginAuditService.class);

    private final LoginAuditRepository loginAuditRepository;
    private final UserRepository userRepository;
    private final UserAgentParser userAgentParser;

    public LoginAuditService(
            LoginAuditRepository loginAuditRepository,
            UserRepository userRepository,
            UserAgentParser userAgentParser) {

        this.loginAuditRepository = loginAuditRepository;
        this.userRepository = userRepository;
        this.userAgentParser = userAgentParser;
    }

    @Transactional
    public LoginAudit recordSuccess(
            Long usersDetailsId,
            String authMethod,
            HttpServletRequest request,
            String sessionId) {

        if (usersDetailsId == null) {
            throw new IllegalArgumentException("Authenticated user id is required for login audit.");
        }

        requireAuthMethod(authMethod);

        if (sessionId == null || sessionId.isBlank() || sessionId.length() > SESSION_ID_MAX_LENGTH) {
            throw new IllegalArgumentException("A usable session id is required for login audit.");
        }

        OffsetDateTime loginAt = OffsetDateTime.now();

        LoginAudit audit = newAudit(authMethod, request);
        audit.setUsersDetailsId(usersDetailsId);
        audit.setLoginResult(RESULT_SUCCESS);
        audit.setSessionId(sessionId);
        audit.setSessionStatus(STATUS_ACTIVE);
        audit.setSessionExpiresAt(loginAt.plus(SESSION_LIFETIME));
        audit.setLoginAt(loginAt);
        audit.setUpdatedAt(loginAt);

        LoginAudit saved = loginAuditRepository.saveAndFlush(audit);

        if (saved.getId() == null) {
            throw new IllegalStateException("PostgreSQL did not return a login_audit id.");
        }

        log.info(
                "Stored successful login_audit id {} for users_details id {}",
                saved.getId(),
                usersDetailsId
        );

        return saved;
    }

    @Transactional
    public void recordFailure(
            String authMethod,
            String failureReason,
            String emailId,
            Long knownUsersDetailsId,
            HttpServletRequest request) {

        requireAuthMethod(authMethod);

        if (!FAILURE_REASONS.contains(failureReason)) {
            throw new IllegalArgumentException("Unsupported login failure reason.");
        }

        LoginAudit audit = newAudit(authMethod, request);
        audit.setUsersDetailsId(resolveUsersDetailsId(knownUsersDetailsId, emailId));
        audit.setLoginResult(RESULT_FAILURE);
        audit.setFailureReason(failureReason);
        audit.setLoginAt(OffsetDateTime.now());
        audit.setUpdatedAt(audit.getLoginAt());

        LoginAudit saved = loginAuditRepository.saveAndFlush(audit);

        if (saved.getId() == null) {
            throw new IllegalStateException("PostgreSQL did not return a login_audit id.");
        }

        log.info(
                "Stored failed login_audit id {} reason {}",
                saved.getId(),
                failureReason
        );
    }

    @Transactional
    public void markLoggedOut(Long loginAuditId) {

        if (loginAuditId == null) {
            throw new IllegalArgumentException("loginAuditId is required to update logout.");
        }

        LoginAudit audit = loginAuditRepository.findById(loginAuditId)
                .orElseThrow(() -> new IllegalStateException(
                        "login_audit row " + loginAuditId + " was not found."
                ));

        if (!RESULT_SUCCESS.equals(audit.getLoginResult())
                || !STATUS_ACTIVE.equals(audit.getSessionStatus())) {

            throw new IllegalStateException(
                    "login_audit row " + loginAuditId + " is not an active successful login."
            );
        }

        OffsetDateTime now = OffsetDateTime.now();
        audit.setSessionStatus(STATUS_LOGGED_OUT);
        audit.setLogoutAt(now);
        audit.setUpdatedAt(now);
        loginAuditRepository.saveAndFlush(audit);

        log.info("Updated login_audit id {} to LOGGED_OUT", loginAuditId);
    }

    public List<LoginAudit> activeSessions(Long userId) {
        if (userId == null) {
            return List.of();
        }
        OffsetDateTime now = OffsetDateTime.now();
        return loginAuditRepository
                .findByUsersDetailsIdAndLoginResultAndSessionStatusOrderByLoginAtDesc(
                        userId,
                        RESULT_SUCCESS,
                        STATUS_ACTIVE)
                .stream()
                .filter(row -> row.getSessionExpiresAt() == null || row.getSessionExpiresAt().isAfter(now))
                .toList();
    }

    /** Formatted latest successful login per user for the Users list. */
    public Map<Long, String> latestSuccessLoginLabels() {
        Map<Long, String> labels = new HashMap<>();
        for (Object[] row : loginAuditRepository.findLatestSuccessLoginByUser(RESULT_SUCCESS)) {
            if (row == null || row.length < 2 || !(row[0] instanceof Number userId)) {
                continue;
            }
            OffsetDateTime loginAt = toOffsetDateTime(row[1]);
            if (loginAt == null) {
                continue;
            }
            labels.put(
                    userId.longValue(),
                    LAST_LOGIN.format(loginAt.atZoneSameInstant(INDIA))
            );
        }
        return labels;
    }

    private static OffsetDateTime toOffsetDateTime(Object value) {
        if (value instanceof OffsetDateTime offsetDateTime) {
            return offsetDateTime;
        }
        if (value instanceof java.sql.Timestamp timestamp) {
            return timestamp.toInstant().atZone(INDIA).toOffsetDateTime();
        }
        if (value instanceof java.time.Instant instant) {
            return OffsetDateTime.ofInstant(instant, INDIA);
        }
        return null;
    }

    @Transactional
    public void signOutOwnedSession(Long userId, Long loginAuditId) {
        if (userId == null || loginAuditId == null) {
            throw new IllegalArgumentException("A signed-in user and session are required.");
        }
        LoginAudit audit = loginAuditRepository.findById(loginAuditId)
                .orElseThrow(() -> new IllegalArgumentException("That session was not found."));
        if (!userId.equals(audit.getUsersDetailsId())) {
            throw new IllegalArgumentException("That session was not found.");
        }
        markLoggedOut(loginAuditId);
    }

    @Transactional
    public void signOutOtherSessions(Long userId, Long currentAuditId) {
        if (userId == null) {
            throw new IllegalArgumentException("A signed-in user is required.");
        }
        for (LoginAudit audit : activeSessions(userId)) {
            if (audit.getId() == null || audit.getId().equals(currentAuditId)) {
                continue;
            }
            markLoggedOut(audit.getId());
        }
    }

    private LoginAudit newAudit(String authMethod, HttpServletRequest request) {
        ClientDevice client = userAgentParser.parse(request);
        String clientIp = request.getRemoteAddr();

        if (clientIp == null || clientIp.isBlank()) {
            throw new IllegalArgumentException("Client IP address is not available for login audit.");
        }

        LoginAudit audit = new LoginAudit();
        audit.setAuthMethod(authMethod);
        audit.setBrowserName(client.browserName());
        audit.setBrowserVersion(client.browserVersion());
        audit.setOsName(client.osName());
        audit.setOsVersion(client.osVersion());
        audit.setDeviceType(client.deviceType());
        audit.setUserAgent(client.userAgent());
        audit.setClientIp(clientIp.trim());
        return audit;
    }

    private Long resolveUsersDetailsId(Long knownUsersDetailsId, String emailId) {

        if (knownUsersDetailsId != null) {
            return knownUsersDetailsId;
        }

        if (emailId == null || emailId.isBlank()) {
            return null;
        }

        return userRepository.findByEmailIdIgnoreCase(emailId.trim())
                .map(user -> user.getId())
                .orElse(null);
    }

    private void requireAuthMethod(String authMethod) {
        if (!AUTH_METHODS.contains(authMethod)) {
            throw new IllegalArgumentException("Unsupported authentication method.");
        }
    }
}
