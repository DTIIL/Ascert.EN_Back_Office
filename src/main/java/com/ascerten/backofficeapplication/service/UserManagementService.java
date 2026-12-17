
package com.ascerten.backofficeapplication.service;

import com.ascerten.backofficeapplication.entity.FactoryDetails;
import com.ascerten.backofficeapplication.entity.FactoryOperator;
import com.ascerten.backofficeapplication.entity.MasterOperatorStatus;
import com.ascerten.backofficeapplication.entity.StationDetails;
import com.ascerten.backofficeapplication.entity.User;
import com.ascerten.backofficeapplication.entity.MasterUserRole;
import com.ascerten.backofficeapplication.repository.FactoryDetailsRepository;
import com.ascerten.backofficeapplication.repository.FactoryOperatorRepository;
import com.ascerten.backofficeapplication.repository.MasterOperatorStatusRepository;
import com.ascerten.backofficeapplication.repository.StationDetailsRepository;
import com.ascerten.backofficeapplication.repository.UserRepository;
import com.ascerten.backofficeapplication.repository.MasterUserRoleRepository;
import com.ascerten.backofficeapplication.enums.SubscriberStatus;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;

@Service
public class UserManagementService {

    private static final String UPPERCASE =
            "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

    private static final String LOWERCASE =
            "abcdefghijklmnopqrstuvwxyz";

    private static final String NUMBERS =
            "0123456789";

    private static final String SPECIAL =
            "!@#$%&*";

    private static final String ALL_CHARACTERS =
            UPPERCASE + LOWERCASE + NUMBERS + SPECIAL;

    private static final SecureRandom SECURE_RANDOM =
            new SecureRandom();

    private static final String FACTORY_SUPERVISOR_ROLE = "Factory Supervisor";

    private final UserRepository userRepository;
    private final MasterUserRoleRepository roleRepository;
    private final FactoryDetailsRepository factoryDetailsRepository;
    private final StationDetailsRepository stationDetailsRepository;
    private final MasterOperatorStatusRepository operatorStatusRepository;
    private final FactoryOperatorRepository factoryOperatorRepository;

    public UserManagementService(
            UserRepository userRepository,
            MasterUserRoleRepository roleRepository,
            FactoryDetailsRepository factoryDetailsRepository,
            StationDetailsRepository stationDetailsRepository,
            MasterOperatorStatusRepository operatorStatusRepository,
            FactoryOperatorRepository factoryOperatorRepository) {

        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.factoryDetailsRepository = factoryDetailsRepository;
        this.stationDetailsRepository = stationDetailsRepository;
        this.operatorStatusRepository = operatorStatusRepository;
        this.factoryOperatorRepository = factoryOperatorRepository;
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

    public List<FactoryDetails> getActiveFactories() {
        return factoryDetailsRepository.findByActiveOrderByNameAscIdAsc((short) 1);
    }

    public List<StationDetails> getEnrolledStations() {
        return stationDetailsRepository.findEnrolledActiveStations();
    }

    public List<MasterOperatorStatus> getActiveOperatorStatuses() {
        return operatorStatusRepository.findByActiveOrderById((short) 1);
    }

    @Transactional
    public void addFactoryOperator(
            String operatorName,
            String operatorId,
            String factoryId,
            String stationId,
            String operatorStatus,
            Long createdBy,
            String createdIp) {

        String normalizedName = operatorName == null ? "" : operatorName.trim();
        if (normalizedName.isEmpty()) {
            throw new IllegalArgumentException("Please enter operator name.");
        }
        if (normalizedName.length() > 100) {
            throw new IllegalArgumentException(
                    "Operator name cannot exceed 100 characters."
            );
        }

        String normalizedOperatorId = operatorId == null ? "" : operatorId.trim();
        if (normalizedOperatorId.isEmpty()) {
            throw new IllegalArgumentException("Please enter operator ID.");
        }
        if (normalizedOperatorId.length() > 50) {
            throw new IllegalArgumentException(
                    "Operator ID cannot exceed 50 characters."
            );
        }
        if (factoryOperatorRepository.existsByOperatorIdIgnoreCase(normalizedOperatorId)) {
            throw new IllegalArgumentException(
                    "An operator with this ID already exists."
            );
        }

        Integer factoryKey = parseId(factoryId);
        FactoryDetails factory = factoryKey == null
                ? null
                : factoryDetailsRepository.findById(factoryKey).orElse(null);
        if (factory == null || factory.getActive() == null || factory.getActive() != 1) {
            throw new IllegalArgumentException("Please select a factory.");
        }

        Integer stationKey = parseId(stationId);
        StationDetails station = stationKey == null
                ? null
                : stationDetailsRepository.findById(stationKey).orElse(null);
        if (station == null
                || station.getActive() == null
                || station.getActive() != 1
                || station.getEnrolledAt() == null
                || !factoryKey.equals(station.getFactoryId())) {
            throw new IllegalArgumentException(
                    "Please select a station for the selected factory."
            );
        }

        Integer statusKey = parseId(operatorStatus);
        MasterOperatorStatus status = statusKey == null
                ? null
                : operatorStatusRepository.findById(statusKey).orElse(null);
        if (status == null || status.getActive() == null || status.getActive() != 1) {
            throw new IllegalArgumentException("Please select a status.");
        }

        MasterUserRole supervisorRole = roleRepository
                .findFirstByUserRoleIgnoreCaseAndActive(
                        FACTORY_SUPERVISOR_ROLE,
                        (short) 1
                )
                .orElseThrow(() -> new IllegalArgumentException(
                        "Factory Supervisor role is not available."
                ));

        if (createdBy == null || userRepository.findById(createdBy).isEmpty()) {
            throw new IllegalArgumentException(
                    "Unable to determine the signed-in user."
            );
        }

        if (createdIp == null || createdIp.isBlank()) {
            throw new IllegalArgumentException(
                    "Unable to determine the creator IP address."
            );
        }

        FactoryOperator operator = new FactoryOperator();
        operator.setOperatorName(normalizedName);
        operator.setOperatorId(normalizedOperatorId);
        operator.setFactory(factoryKey);
        operator.setStation(stationKey);
        operator.setStatus(statusKey);
        operator.setUserRole(supervisorRole.getId());
        operator.setCreatedBy(createdBy);
        operator.setCreatedDatetime(OffsetDateTime.now());
        operator.setCreatedIp(createdIp);

        factoryOperatorRepository.save(operator);
    }

    private Integer parseId(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Integer.valueOf(value.trim());
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    // All roles, active or not, keyed by ID for displaying existing assignments.
    public Map<Integer, MasterUserRole> getRolesById() {

        Map<Integer, MasterUserRole> rolesById = new LinkedHashMap<>();

        for (MasterUserRole role : roleRepository.findAll(Sort.by("id"))) {
            rolesById.put(role.getId(), role);
        }

        return rolesById;
    }

    // Generate a random 8-character password.
    private String generatePassword() {

        List<Character> characters = new ArrayList<>();

        // Ensure at least one character from each category.
        characters.add(randomCharacter(UPPERCASE));
        characters.add(randomCharacter(LOWERCASE));
        characters.add(randomCharacter(NUMBERS));
        characters.add(randomCharacter(SPECIAL));

        // Fill the remaining four characters.
        while (characters.size() < 8) {
            characters.add(randomCharacter(ALL_CHARACTERS));
        }

        // Shuffle characters to avoid predictable positions.
        Collections.shuffle(characters, SECURE_RANDOM);

        StringBuilder password = new StringBuilder();

        for (Character character : characters) {
            password.append(character);
        }

        return password.toString();
    }

    private char randomCharacter(String characters) {
        return characters.charAt(
                SECURE_RANDOM.nextInt(characters.length())
        );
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
    public String addUser(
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

        String normalizedUsername = uniqueUsernameFromEmail(normalizedEmail, null);

        if (createdIp == null || createdIp.isBlank()) {
            throw new IllegalArgumentException(
                    "Unable to determine the creator IP address."
            );
        }

        // Generate the password automatically.
        String generatedPassword = generatePassword();

        User user = new User();

        user.setName(name.trim());
        user.setUsername(normalizedUsername);
        user.setEmailId(normalizedEmail);
        user.setMobileNumber(Long.valueOf(mobileNumber));
        user.setUserRole(roleId);
        user.setStatus(status);

        // Store generated password as plain text for the current phase.
        user.setPassword(generatedPassword);

        user.setCreatedDate(OffsetDateTime.now());
        user.setCreatedIp(createdIp);

        userRepository.save(user);

        // Return the generated password to the controller.
        return generatedPassword;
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

        String normalizedUsername = user.getUsername();
        if (normalizedUsername == null || normalizedUsername.isBlank()) {
            normalizedUsername = uniqueUsernameFromEmail(normalizedEmail, id);
        } else {
            normalizedUsername = normalizedUsername.trim();
        }

        if (updatedIp == null || updatedIp.isBlank()) {
            throw new IllegalArgumentException(
                    "Unable to determine the updater IP address."
            );
        }

        user.setName(name.trim());
        user.setUsername(normalizedUsername);
        user.setEmailId(normalizedEmail);
        user.setMobileNumber(Long.valueOf(mobileNumber));
        user.setUserRole(roleId);
        user.setStatus(status);
        user.setUpdatedDate(OffsetDateTime.now());
        user.setUpdatedIp(updatedIp);

        userRepository.save(user);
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

    // Keep the stored username unique without collecting it on the Users page.
    private String uniqueUsernameFromEmail(String email, Long excludeId) {
        String localPart = email;
        int at = email.indexOf('@');
        if (at > 0) {
            localPart = email.substring(0, at);
        }

        String base = localPart.replaceAll("[^A-Za-z0-9._-]", "");
        if (base.isBlank()) {
            base = "user";
        }
        if (base.length() > 25) {
            base = base.substring(0, 25);
        }

        String candidate = base;
        int suffix = 1;
        while (true) {
            lockUsername(candidate);
            if (!usernameTaken(candidate, excludeId)) {
                return candidate;
            }
            String suffixText = String.valueOf(suffix++);
            int keep = Math.max(1, 25 - suffixText.length());
            candidate = base.substring(0, Math.min(base.length(), keep)) + suffixText;
        }
    }

    private boolean usernameTaken(String username, Long excludeId) {
        if (excludeId == null) {
            return userRepository.existsByUsernameIgnoreCase(username);
        }
        return userRepository.existsByUsernameIgnoreCaseAndIdNot(username, excludeId);
    }

    // Take a transaction-scoped lock on the lower-cased username. It is released
    // automatically on commit or rollback, so a second request for the same
    // username waits and then sees the first user in its duplicate check.
    private void lockUsername(String username) {
        userRepository.lockByKey("users_details.username:" + username.toLowerCase(Locale.ROOT));
    }
}
