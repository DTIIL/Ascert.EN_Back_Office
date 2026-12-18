package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.entity.LoginAudit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LoginAuditRepository extends JpaRepository<LoginAudit, Long> {

    List<LoginAudit> findTop20ByUsersDetailsIdAndLoginResultOrderByLoginAtDesc(
            Long usersDetailsId,
            String loginResult
    );

    Optional<LoginAudit> findFirstByUsersDetailsIdAndLoginResultOrderByLoginAtDesc(
            Long usersDetailsId,
            String loginResult
    );

    List<LoginAudit> findByUsersDetailsIdAndLoginResultAndSessionStatusOrderByLoginAtDesc(
            Long usersDetailsId,
            String loginResult,
            String sessionStatus
    );

    /** Latest successful login timestamp per Back Office user. */
    @Query(value = """
            SELECT DISTINCT ON (la.users_details_id)
                la.users_details_id,
                la.login_at
            FROM public.login_audit la
            WHERE la.login_result = :loginResult
              AND la.users_details_id IS NOT NULL
            ORDER BY la.users_details_id, la.login_at DESC
            """, nativeQuery = true)
    List<Object[]> findLatestSuccessLoginByUser(@Param("loginResult") String loginResult);
}
