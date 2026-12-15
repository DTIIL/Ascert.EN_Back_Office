
package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.entity.User;
import com.ascerten.backofficeapplication.entity.MasterUserRole;
import com.ascerten.backofficeapplication.repository.UserRepository;
import com.ascerten.backofficeapplication.repository.MasterUserRoleRepository;
import com.ascerten.backofficeapplication.enums.SubscriberStatus;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;

@Service
public class UserManagementService {

    private final UserRepository userRepository;
    private final MasterUserRoleRepository roleRepository;

    public UserManagementService(
            UserRepository userRepository,
            MasterUserRoleRepository roleRepository) {

        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
    }

    public List<User> getAllUsers() {
        return userRepository.findAll();
    }

    public User getUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found."));
    }

    public List<MasterUserRole> getActiveRoles() {
        return roleRepository.findByActiveOrderById((short) 1);
    }

    // All roles, active or not, keyed by ID for displaying existing assignments.
    public Map<Integer, MasterUserRole> getRolesById() {

        Map<Integer, MasterUserRole> rolesById = new LinkedHashMap<>();

        for (MasterUserRole role : roleRepository.findAll(Sort.by("id"))) {
            rolesById.put(role.getId(), role);
        }

        return rolesById;
    }

    private void validateUser(
            String name,
            String email,
            String mobileNumber,
            Integer roleId,
            Short status,
            Integer currentRoleId) {

        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Please enter full name."
            );
        }

        if (name.trim().length() > 100) {
            throw new IllegalArgumentException(
                    "Name cannot exceed 100 characters."
            );
        }

        if (email == null ||
                !email.trim().matches(
                        "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {

            throw new IllegalArgumentException(
                    "Please enter a valid email address."
            );
        }

        if (email.trim().length() > 150) {
            throw new IllegalArgumentException(
                    "Email ID cannot exceed 150 characters."
            );
        }

        if (mobileNumber == null ||
                !mobileNumber.matches("[0-9]{10}")) {

            throw new IllegalArgumentException(
                    "Please enter a valid 10-digit mobile number."
            );
        }

        // A user may keep their current role after it is deactivated,
        // but an inactive role can never be newly assigned.
        boolean keepsCurrentRole = currentRoleId != null
                && Objects.equals(roleId, currentRoleId);

        if (roleId == null ||
                roleRepository.findById(roleId)
                        .filter(role -> keepsCurrentRole
                                || (role.getActive() != null
                                && role.getActive() == 1))
                        .isEmpty()) {

            throw new IllegalArgumentException(
                    "Please select a valid role."
            );
        }

        // Validate subscriber status using the enum.
        if (status == null ||
                !isValidSubscriberStatus(status)) {

            throw new IllegalArgumentException(
                    "Please select a valid status."
            );
        }
    }

    // Check whether the supplied status code exists in SubscriberStatus.
    private boolean isValidSubscriberStatus(Short status) {

        for (SubscriberStatus subscriberStatus : SubscriberStatus.values()) {
            if (subscriberStatus.getCode() == status) {
                return true;
            }
        }

        return false;
    }

    @Transactional
    public void addUser(
            String name,
            String email,
            String mobileNumber,
            Integer roleId,
            Short status,
            String createdIp) {

        validateUser(
                name,
                email,
                mobileNumber,
                roleId,
                status,
                null
        );

        String normalizedEmail = email.trim();

        // uq_users_email uniquely indexes lower(email_id) for every status.
        if (userRepository.existsByEmailIdIgnoreCase(normalizedEmail)) {
            throw new IllegalArgumentException(
                    "A user with this email address already exists."
            );
        }

        // SSO login uses email; username is still stored for DB uniqueness.
        String normalizedUsername = allocateUsernameFromEmail(normalizedEmail);

        if (createdIp == null || createdIp.isBlank()) {
            throw new IllegalArgumentException(
                    "Unable to determine the creator IP address."
            );
        }

        User user = new User();

        user.setName(name.trim());
        user.setUsername(normalizedUsername);
        user.setEmailId(normalizedEmail);
        user.setMobileNumber(Long.valueOf(mobileNumber));
        user.setUserRole(roleId);
        user.setStatus(status);
        // SSO-only sign-in: no password is generated or used for login.
        // Empty string avoids a DB NOT NULL failure without a schema change.
        user.setPassword("");

        user.setCreatedDate(OffsetDateTime.now());
        user.setCreatedIp(createdIp);

        userRepository.save(user);
    }

    @Transactional
    public void updateUser(
            Long id,
            String name,
            String email,
            String mobileNumber,
            Integer roleId,
            Short status,
            String updatedIp) {

        User user = getUserById(id);

        validateUser(
                name,
                email,
                mobileNumber,
                roleId,
                status,
                user.getUserRole()
        );

        String normalizedEmail = email.trim();

        // uq_users_email uniquely indexes lower(email_id) for every status.
        if (userRepository.existsByEmailIdIgnoreCaseAndIdNot(normalizedEmail, id)) {
            throw new IllegalArgumentException(
                    "A user with this email address already exists."
            );
        }

        if (updatedIp == null || updatedIp.isBlank()) {
            throw new IllegalArgumentException(
                    "Unable to determine the updater IP address."
            );
        }

        user.setName(name.trim());
        // Username is not editable under SSO-only login; keep existing value.
        user.setEmailId(normalizedEmail);
        user.setMobileNumber(Long.valueOf(mobileNumber));
        user.setUserRole(roleId);
        user.setStatus(status);
        user.setUpdatedDate(OffsetDateTime.now());
        user.setUpdatedIp(updatedIp);

        userRepository.save(user);
    }

    /**
     * Builds a unique username from the email local-part for DB storage.
     * Not shown in the UI under SSO-only login.
     */
    private String allocateUsernameFromEmail(String email) {
        String local = email;
        int at = email.indexOf('@');
        if (at > 0) {
            local = email.substring(0, at);
        }
        String base = local.replaceAll("[^A-Za-z0-9._-]", "");
        if (base.isBlank()) {
            base = "user";
        }
        if (base.length() > 25) {
            base = base.substring(0, 25);
        }

        lockUsername(base);
        if (!userRepository.existsByUsernameIgnoreCase(base)) {
            return base;
        }

        for (int suffix = 1; suffix < 1000; suffix++) {
            String suffixText = String.valueOf(suffix);
            int maxBase = Math.max(1, 25 - suffixText.length());
            String candidate = base.substring(0, Math.min(base.length(), maxBase)) + suffixText;
            lockUsername(candidate);
            if (!userRepository.existsByUsernameIgnoreCase(candidate)) {
                return candidate;
            }
        }

        throw new IllegalArgumentException(
                "Unable to allocate a unique username for this email."
        );
    }

    @Transactional
    public void updateOwnProfile(
            Long id,
            String name,
            String mobileNumber,
            String updatedIp) {

        User user = getUserById(id);

        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Please enter full name.");
        }
        if (name.trim().length() > 100) {
            throw new IllegalArgumentException("Name cannot exceed 100 characters.");
        }

        String digits = mobileNumber == null ? "" : mobileNumber.replaceAll("\\D", "");
        if (digits.startsWith("91") && digits.length() == 12) {
            digits = digits.substring(2);
        }
        if (!digits.matches("[0-9]{10}")) {
            throw new IllegalArgumentException("Please enter a valid 10-digit mobile number.");
        }

        if (updatedIp == null || updatedIp.isBlank()) {
            throw new IllegalArgumentException("Unable to determine the updater IP address.");
        }

        user.setName(name.trim());
        user.setMobileNumber(Long.valueOf(digits));
        user.setUpdatedDate(OffsetDateTime.now());
        user.setUpdatedIp(updatedIp);
        userRepository.save(user);
    }

    // Take a transaction-scoped lock on the lower-cased username. It is released
    // automatically on commit or rollback, so a second request for the same
    // username waits and then sees the first user in its duplicate check.
    private void lockUsername(String username) {
        userRepository.lockByKey("users_details.username:" + username.toLowerCase(Locale.ROOT));
    }
}
