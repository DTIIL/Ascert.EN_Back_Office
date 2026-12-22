package com.ascerten.backofficeapplication.repository;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Repository;

import com.ascerten.backofficeapplication.dto.FactoryLotRow;
import com.ascerten.backofficeapplication.util.FactorySerials;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

@Repository
public class FactoryUnitRepository {

    private static final long LOT_LOCK_KEY = 101102103L;

    @PersistenceContext
    private EntityManager entityManager;

    public void lockLotGeneration() {
        entityManager
                .createNativeQuery("SELECT pg_advisory_xact_lock(:lockKey)")
                .setParameter("lockKey", LOT_LOCK_KEY)
                .getResultList();
    }

    public int maxNumericBatchId() {
        Object value = entityManager
                .createNativeQuery("""
                        SELECT COALESCE(MAX(batch_id::integer), 0)
                        FROM factory_unit
                        WHERE batch_id ~ '^[0-9]{3}$'
                        """)
                .getSingleResult();
        return value == null ? 0 : ((Number) value).intValue();
    }

    public String latestBatchId() {
        List<?> results = entityManager
                .createNativeQuery("""
                        SELECT batch_id
                        FROM factory_unit
                        WHERE batch_id ~ '^[0-9]{3}$'
                        ORDER BY batch_id::integer DESC, id DESC
                        LIMIT 1
                        """)
                .getResultList();
        if (results.isEmpty() || results.get(0) == null) {
            return null;
        }
        return results.get(0).toString();
    }

    public boolean serialExists(String serialNumber) {
        Number count = (Number) entityManager
                .createNativeQuery("""
                        SELECT COUNT(*)
                        FROM factory_unit
                        WHERE serial_number = :serialNumber
                        """)
                .setParameter("serialNumber", serialNumber)
                .getSingleResult();
        return count != null && count.longValue() > 0;
    }

    public void insertExpected(Long createdBy, String batchId, String serialNumber) {
        entityManager
                .createNativeQuery("""
                        INSERT INTO factory_unit (status, created_by, batch_id, serial_number)
                        VALUES ('EXPECTED', :createdBy, :batchId, :serialNumber)
                        """)
                .setParameter("createdBy", createdBy)
                .setParameter("batchId", batchId)
                .setParameter("serialNumber", serialNumber)
                .executeUpdate();
    }

    public List<FactoryLotRow> findLot(String batchId) {
        List<?> results = entityManager
                .createNativeQuery("""
                        SELECT serial_number, batch_id, status, created_datetime
                        FROM factory_unit
                        WHERE batch_id = :batchId
                        ORDER BY serial_number
                        """)
                .setParameter("batchId", batchId)
                .getResultList();
        List<FactoryLotRow> rows = new ArrayList<>();
        for (Object result : results) {
            Object[] row = (Object[]) result;
            String serial = text(row[0]);
            boolean parsed = FactorySerials.isValid(serial, text(row[1]));
            rows.add(new FactoryLotRow(
                    serial,
                    text(row[1]),
                    parsed ? FactorySerials.vendorCode(serial) : "",
                    parsed ? FactorySerials.runningNumber(serial) : "",
                    parsed ? FactorySerials.checkDigitOf(serial) : "",
                    text(row[2]),
                    toOffsetDateTime(row[3])
            ));
        }
        return rows;
    }

    private static String text(Object value) {
        return value == null ? null : value.toString();
    }

    private static OffsetDateTime toOffsetDateTime(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof OffsetDateTime offsetDateTime) {
            return offsetDateTime;
        }
        if (value instanceof java.sql.Timestamp timestamp) {
            return timestamp.toInstant().atOffset(java.time.ZoneOffset.UTC);
        }
        if (value instanceof java.time.Instant instant) {
            return instant.atOffset(java.time.ZoneOffset.UTC);
        }
        return null;
    }
}
