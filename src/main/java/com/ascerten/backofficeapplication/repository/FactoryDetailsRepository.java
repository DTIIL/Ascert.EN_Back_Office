package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.entity.FactoryDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FactoryDetailsRepository extends JpaRepository<FactoryDetails, Integer> {

    List<FactoryDetails> findByActiveOrderByNameAscIdAsc(Short active);
}
