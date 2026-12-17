package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.entity.LoginAudit;
import org.springframework.data.jpa.repository.JpaRepository;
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
}
