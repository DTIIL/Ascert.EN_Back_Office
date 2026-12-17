package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.entity.User;

/**
 * Outcome of validating a Microsoft SSO identity against Back Office users.
 */
public record MicrosoftSsoAuthResult(
        User user,
        Long usersDetailsId,
        String loginErrorCode,
        String auditFailureReason) {

    public static MicrosoftSsoAuthResult success(User user) {
        return new MicrosoftSsoAuthResult(user, user.getId(), null, null);
    }

    public static MicrosoftSsoAuthResult failure(
            String loginErrorCode,
            String auditFailureReason) {
        return new MicrosoftSsoAuthResult(null, null, loginErrorCode, auditFailureReason);
    }

    public static MicrosoftSsoAuthResult failure(
            User knownUser,
            String loginErrorCode,
            String auditFailureReason) {
        Long id = knownUser == null ? null : knownUser.getId();
        return new MicrosoftSsoAuthResult(null, id, loginErrorCode, auditFailureReason);
    }

    public boolean isSuccess() {
        return user != null;
    }
}
