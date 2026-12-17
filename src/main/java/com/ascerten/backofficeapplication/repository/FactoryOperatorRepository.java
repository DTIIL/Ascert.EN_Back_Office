package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.entity.FactoryOperator;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface FactoryOperatorRepository extends JpaRepository<FactoryOperator, Long> {

    boolean existsByOperatorIdIgnoreCase(String operatorId);
}
