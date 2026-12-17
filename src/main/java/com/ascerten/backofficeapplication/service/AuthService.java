package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.entity.User;
import com.ascerten.backofficeapplication.entity.MasterUserRole;
import com.ascerten.backofficeapplication.enums.SubscriberStatus;
import com.ascerten.backofficeapplication.repository.UserRepository;

import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final RoleAccessService roleAccessService;

    public AuthService(
            UserRepository userRepository,
            RoleAccessService roleAccessService) {

        this.userRepository = userRepository;
        this.roleAccessService = roleAccessService;
    }

    /**
     * Validates a Microsoft SSO email against Back Office users and returns
     * a specific failure reason when sign-in must be denied.
     */
    public MicrosoftSsoAuthResult authenticateMicrosoft(String emailId) {

        if (emailId == null || emailId.trim().isEmpty()) {
            return MicrosoftSsoAuthResult.failure(
                    "sso_identity_missing",
                    LoginAuditService.FAILURE_SSO_IDENTITY_MISSING
            );
        }

        String normalizedEmail = emailId.trim();

        Optional<User> userOptional =
                userRepository.findByEmailIdIgnoreCase(normalizedEmail);

        if (userOptional.isEmpty()) {
            return MicrosoftSsoAuthResult.failure(
                    "not_registered",
                    LoginAuditService.FAILURE_NOT_REGISTERED
            );
        }

        User user = userOptional.get();
        Short status = user.getStatus();

        if (status != null && status == SubscriberStatus.PENDING.getCode()) {
            return MicrosoftSsoAuthResult.failure(
                    user,
                    "account_pending",
                    LoginAuditService.FAILURE_PENDING
            );
        }

        if (status != null && status == SubscriberStatus.INACTIVE.getCode()) {
            return MicrosoftSsoAuthResult.failure(
                    user,
                    "account_inactive",
                    LoginAuditService.FAILURE_INACTIVE
            );
        }

        if (!roleAccessService.isActiveUser(user)) {
            return MicrosoftSsoAuthResult.failure(
                    user,
                    "account_inactive",
                    LoginAuditService.FAILURE_INACTIVE
            );
        }

        Optional<MasterUserRole> roleOptional =
                roleAccessService.activeRole(user);

        if (roleOptional.isEmpty()) {
            return MicrosoftSsoAuthResult.failure(
                    user,
                    "role_inactive",
                    LoginAuditService.FAILURE_INACTIVE
            );
        }

        String roleName = roleOptional.get().getUserRole();

        if (!roleAccessService.isSupportedRole(roleName)) {
            return MicrosoftSsoAuthResult.failure(
                    user,
                    "role_unsupported",
                    LoginAuditService.FAILURE_UNSUPPORTED_ROLE
            );
        }

        return MicrosoftSsoAuthResult.success(user);
    }
}
