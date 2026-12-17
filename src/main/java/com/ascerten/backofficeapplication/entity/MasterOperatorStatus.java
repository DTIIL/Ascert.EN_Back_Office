package com.ascerten.backofficeapplication.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "master_operator_status", schema = "public")
public class MasterOperatorStatus {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @Column(name = "name", nullable = false, length = 20)
    private String name;

    @Column(name = "active", nullable = false)
    private Short active;

    public Integer getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public Short getActive() {
        return active;
    }
}
