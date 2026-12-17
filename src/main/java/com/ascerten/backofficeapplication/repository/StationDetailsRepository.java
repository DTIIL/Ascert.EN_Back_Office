package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.entity.StationDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface StationDetailsRepository extends JpaRepository<StationDetails, Integer> {

    @Query("""
            SELECT station
            FROM StationDetails station
            WHERE station.active = 1
              AND station.enrolledAt IS NOT NULL
            ORDER BY station.factoryId ASC, station.name ASC, station.id ASC
            """)
    List<StationDetails> findEnrolledActiveStations();
}
