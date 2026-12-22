package com.ascerten.backofficeapplication.repository;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class FactoryProvisioningRepository {

    @PersistenceContext
    private EntityManager entityManager;

    // Factory list: every QDSD, enriched with the latest linked factory_attempt.
    // Secure Element ID and Factory ID come from factory_attempt (se050_uid / lot).
    public List<Object[]> findAllDevices() {

        String sql = """
            SELECT
                q.qdsd_id,
                fa.se050_uid,
                fa.lot,
                ms.status,
                COALESCE(q.public_key, fa.device_public_key),
                CASE
                    WHEN q.vendor_attestation IS NOT NULL
                        THEN encode(q.vendor_attestation, 'base64')
                    ELSE fa.se050_attestation
                END,
                COALESCE(q.qc_data, fa.qc_log),
                q.firmware_version,
                q.created_date,
                COALESCE(q.updated_date, fa.created_date, q.created_date),
                q.lifecycle,
                q.binding_no,
                q.keygen_counter,
                q.sign_counter,
                fa.device_id,
                fa.failure_outcome,
                fa.failure_reason,
                fa.attest_verified,
                fa.device_cert_hash
            FROM qdsd_details q
            JOIN master_qdsd_status ms
                ON ms.id = q.status
            LEFT JOIN LATERAL (
                SELECT
                    a.se050_uid,
                    a.lot,
                    a.device_public_key,
                    a.se050_attestation,
                    a.qc_log,
                    a.created_date,
                    a.device_id,
                    a.failure_outcome,
                    a.failure_reason,
                    a.attest_verified,
                    a.device_cert_hash
                FROM factory_attempt a
                WHERE a.qdsd_details_id = q.id
                ORDER BY a.created_date DESC NULLS LAST, a.id DESC
                LIMIT 1
            ) fa ON TRUE
            ORDER BY COALESCE(q.updated_date, fa.created_date, q.created_date) DESC NULLS LAST,
                     q.id DESC
            """;

        return entityManager
                .createNativeQuery(sql)
                .getResultList();
    }

    public Object[] findDeviceByQdsdId(String qdsdId) {

        String sql = """
            SELECT
                q.qdsd_id,
                fa.se050_uid,
                fa.lot,
                ms.status,
                COALESCE(q.public_key, fa.device_public_key),
                CASE
                    WHEN q.vendor_attestation IS NOT NULL
                        THEN encode(q.vendor_attestation, 'base64')
                    ELSE fa.se050_attestation
                END,
                COALESCE(q.qc_data, fa.qc_log),
                q.firmware_version,
                q.created_date,
                COALESCE(q.updated_date, fa.created_date, q.created_date),
                q.lifecycle,
                q.binding_no,
                q.keygen_counter,
                q.sign_counter,
                fa.device_id,
                fa.failure_outcome,
                fa.failure_reason,
                fa.attest_verified,
                fa.device_cert_hash
            FROM qdsd_details q
            JOIN master_qdsd_status ms
                ON ms.id = q.status
            LEFT JOIN LATERAL (
                SELECT
                    a.se050_uid,
                    a.lot,
                    a.device_public_key,
                    a.se050_attestation,
                    a.qc_log,
                    a.created_date,
                    a.device_id,
                    a.failure_outcome,
                    a.failure_reason,
                    a.attest_verified,
                    a.device_cert_hash
                FROM factory_attempt a
                WHERE a.qdsd_details_id = q.id
                ORDER BY a.created_date DESC NULLS LAST, a.id DESC
                LIMIT 1
            ) fa ON TRUE
            WHERE q.qdsd_id = :qdsdId
            """;

        List<?> results = entityManager
                .createNativeQuery(sql)
                .setParameter("qdsdId", qdsdId)
                .getResultList();

        if (results.isEmpty()) {
            return null;
        }

        return (Object[]) results.get(0);
    }
}
