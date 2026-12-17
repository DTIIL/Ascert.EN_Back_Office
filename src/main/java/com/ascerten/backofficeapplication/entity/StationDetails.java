package com.ascerten.backofficeapplication.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.OffsetDateTime;

@Entity
@Table(name = "station_details", schema = "public")
public class StationDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @Column(name = "name", nullable = false, length = 100)
    private String name;

    @Column(name = "factory_id", nullable = false)
    private Integer factoryId;

    @Column(name = "active", nullable = false)
    private Short active;

    @Column(name = "enrolled_at")
    private OffsetDateTime enrolledAt;

    public Integer getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public Integer getFactoryId() {
        return factoryId;
    }

    public Short getActive() {
        return active;
    }

    public OffsetDateTime getEnrolledAt() {
        return enrolledAt;
    }
}
