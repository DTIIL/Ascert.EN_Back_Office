package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.entity.MasterOperatorStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MasterOperatorStatusRepository
        extends JpaRepository<MasterOperatorStatus, Integer> {

    List<MasterOperatorStatus> findByActiveOrderById(Short active);
}
