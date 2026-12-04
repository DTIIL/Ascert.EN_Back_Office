
package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.dto.ReportRowProjection;
import com.ascerten.backofficeapplication.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByEmailIdIgnoreCase(String emailId);

    boolean existsByEmailIdIgnoreCase(String emailId);

    boolean existsByEmailIdIgnoreCaseAndIdNot(
            String emailId,
            Long id
    );

    // Check whether an active user already exists with the given email.
    boolean existsByEmailIdIgnoreCaseAndStatus(
            String emailId,
            Short status
    );

    // Exclude the current user while checking for another active user.
    boolean existsByEmailIdIgnoreCaseAndStatusAndIdNot(
            String emailId,
            Short status,
            Long id
    );

    boolean existsByUsernameIgnoreCase(String username);

    boolean existsByUsernameIgnoreCaseAndIdNot(String username, Long id);

    // Transaction-level advisory lock. Concurrent requests for the same key
    // wait here until the other transaction commits or rolls back, so the
    // username duplicate check and the save cannot interleave.
    @Query(value = "SELECT 1 FROM (SELECT pg_advisory_xact_lock(hashtext(:key)) AS locked) AS lock_result",
            nativeQuery = true)
    Integer lockByKey(@Param("key") String key);

    @Query(value = """
            SELECT
                u.id AS "recordId",
                NULL::varchar AS "qdsdId",
                NULL::varchar AS "deviceId",
                NULL::varchar AS "deviceModel",
                u.name AS "subscriberName",
                u.email_id AS "organization",
                r.user_role AS "actionName",
                TO_CHAR(
                    u.created_date AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS "eventDate",
                CASE u.status
                    WHEN 1 THEN 'Active'
                    WHEN 2 THEN 'Inactive'
                    WHEN 3 THEN 'Pending'
                    ELSE CAST(u.status AS varchar)
                END AS "status",
                NULL::varchar AS "serialNumber",
                NULL::varchar AS "certificateType",
                NULL::varchar AS "transactionId",
                NULL::varchar AS "documentName",
                NULL::varchar AS "signingPlatform",
                NULL::varchar AS "signedDate",
                NULL::varchar AS "failureReason"
            FROM public.users_details u
            LEFT JOIN public.master_user_role r
                ON r.id = u.user_role
            ORDER BY u.name ASC NULLS LAST, u.id ASC
            """, nativeQuery = true)
    List<ReportRowProjection> findUserReport();
}
