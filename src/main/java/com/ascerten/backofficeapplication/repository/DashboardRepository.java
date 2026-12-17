package com.ascerten.backofficeapplication.repository;

import com.ascerten.backofficeapplication.enums.SigningStatus;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;

import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public class DashboardRepository {

    @PersistenceContext
    private EntityManager entityManager;

    // Inclusive calendar dates, interpreted as Asia/Kolkata midnights.
    // The end bound is the day after `to`, so the selected end date is included.
    private static final String WINDOW = """
            WITH bounds AS (
                SELECT
                    CAST(:fromDate AS date) AS from_day,
                    CAST(:toDate AS date) AS to_day
            ),
            window_range AS (
                SELECT
                    CAST(from_day AS timestamp) AT TIME ZONE 'Asia/Kolkata' AS window_start,
                    CAST((to_day + 1) AS timestamp) AT TIME ZONE 'Asia/Kolkata' AS window_end,
                    from_day,
                    to_day
                FROM bounds
            ),
            weeks AS (
                SELECT generate_series(
                    date_trunc('week', CAST(from_day AS timestamp)),
                    date_trunc('week', CAST(to_day AS timestamp)),
                    INTERVAL '1 week'
                )::date AS week_start
                FROM window_range
            ),
            """;

    // Same schema rules as QdsdManagerRepository:
    // open pairing only (closed_date IS NULL), pairing-scoped cert/action,
    // Ready/Waiting/Error only when Paired + open pairing.
    private static final String QDSD_STATE = """
            WITH qdsd_state AS (
                SELECT
                    q.id,
                    q.qdsd_id,
                    s.name AS subscriber_name,
                    CASE
                        WHEN LOWER(TRIM(ms.status)) IN ('paired', 'not paired')
                         AND EXISTS (
                            SELECT 1
                            FROM qdsd_mobile_registration pending_pairing
                            WHERE pending_pairing.qdsd_id = q.id
                              AND pending_pairing.status IN (4, 8, 9)
                         )
                        THEN 'Not Paired'
                        ELSE ms.status
                    END AS pairing_status,
                    current_pairing.created_date AS paired_at,
                    CASE
                        WHEN LOWER(TRIM(ms.status)) = 'suspended' THEN 'Suspended'
                        WHEN LOWER(TRIM(ms.status)) = 'lost' THEN 'Lost'
                        WHEN LOWER(TRIM(ms.status)) = 'personalising' THEN 'Personalising'
                        WHEN LOWER(TRIM(ms.status)) = 'not paired' THEN q.lifecycle
                        WHEN EXISTS (
                            SELECT 1
                            FROM qdsd_mobile_registration pending_pairing
                            WHERE pending_pairing.qdsd_id = q.id
                              AND pending_pairing.status IN (4, 8, 9)
                        ) THEN q.lifecycle
                        WHEN LOWER(TRIM(ms.status)) = 'paired'
                             AND current_pairing.id IS NOT NULL
                             AND q.lifecycle IN ('ACTIVE', 'BOUND', 'READY')
                             AND cert.status = 1 THEN 'Ready'
                        WHEN LOWER(TRIM(ms.status)) = 'paired'
                             AND current_pairing.id IS NOT NULL
                             AND q.lifecycle IN ('ACTIVE', 'BOUND', 'READY')
                             AND latest_action.action_name = 'DSC Download Failed'
                            THEN 'Error'
                        WHEN LOWER(TRIM(ms.status)) = 'paired'
                             AND current_pairing.id IS NOT NULL
                             AND q.lifecycle IN ('ACTIVE', 'BOUND', 'READY') THEN 'Waiting for DSC'
                        ELSE q.lifecycle
                    END AS qdsd_status
                FROM qdsd_details q
                JOIN master_qdsd_status ms
                    ON ms.id = q.status
                LEFT JOIN LATERAL (
                    SELECT
                        p.id,
                        p.mobile_device_id,
                        p.binding_no,
                        p.created_date
                    FROM qdsd_pairing p
                    WHERE p.qdsd_id = q.id
                      AND p.closed_date IS NULL
                      AND q.mobile_device_id IS NOT NULL
                      AND p.mobile_device_id = q.mobile_device_id
                      AND p.binding_no = q.binding_no
                    ORDER BY
                        p.created_date DESC NULLS LAST,
                        p.id DESC
                    LIMIT 1
                ) current_pairing ON TRUE
                LEFT JOIN mobile_device_details m
                    ON m.id = current_pairing.mobile_device_id
                LEFT JOIN subscriber_details s
                    ON s.id = m.subscriber_id
                LEFT JOIN LATERAL (
                    SELECT c.status
                    FROM qdsd_downloaded_certificates c
                    WHERE c.qdsd_id = q.id
                      AND current_pairing.id IS NOT NULL
                      AND LOWER(TRIM(ms.status)) = 'paired'
                      AND q.mobile_device_id IS NOT NULL
                      AND s.id IS NOT NULL
                      AND NOT EXISTS (
                          SELECT 1
                          FROM qdsd_mobile_registration pending_pairing
                          WHERE pending_pairing.qdsd_id = q.id
                            AND pending_pairing.status IN (4, 8, 9)
                      )
                      AND (
                          c.pairing_id = current_pairing.id
                          OR (
                              c.pairing_id IS NULL
                              AND c.downloaded_date IS NOT NULL
                              AND c.downloaded_date >= current_pairing.created_date
                              AND NOT EXISTS (
                                  SELECT 1
                                  FROM qdsd_downloaded_certificates x
                                  WHERE x.qdsd_id = q.id
                                    AND x.pairing_id = current_pairing.id
                              )
                          )
                      )
                    ORDER BY
                        CASE WHEN c.pairing_id = current_pairing.id THEN 0 ELSE 1 END,
                        c.downloaded_date DESC NULLS LAST,
                        c.id DESC
                    LIMIT 1
                ) cert ON TRUE
                LEFT JOIN LATERAL (
                    SELECT a.action_name
                    FROM qdsd_action_log l
                    JOIN master_qdsd_action a
                        ON a.id = l.action_id
                    WHERE l.qdsd_id = q.id
                      AND current_pairing.id IS NOT NULL
                      AND (
                          l.pairing_id = current_pairing.id
                          OR (
                              l.pairing_id IS NULL
                              AND l.created_date >= current_pairing.created_date
                              AND NOT EXISTS (
                                  SELECT 1
                                  FROM qdsd_action_log x
                                  JOIN master_qdsd_action xa
                                      ON xa.id = x.action_id
                                  WHERE x.qdsd_id = q.id
                                    AND x.pairing_id = current_pairing.id
                                    AND xa.action_name IN (
                                        'DSC Download Approval Requested',
                                        'DSC Download Approved',
                                        'DSC Download Declined',
                                        'DSC Download Started',
                                        'DSC Installed',
                                        'DSC Download Failed',
                                        'DSC Download Approval Expired'
                                    )
                              )
                          )
                      )
                      AND a.action_name IN (
                          'DSC Download Approval Requested',
                          'DSC Download Approved',
                          'DSC Download Declined',
                          'DSC Download Started',
                          'DSC Installed',
                          'DSC Download Failed',
                          'DSC Download Approval Expired'
                      )
                    ORDER BY
                        CASE WHEN l.pairing_id = current_pairing.id THEN 0 ELSE 1 END,
                        l.created_date DESC NULLS LAST,
                        l.id DESC
                    LIMIT 1
                ) latest_action ON TRUE
            )
            """;

    public List<Object[]> getWeeklyDownloads(LocalDate from, LocalDate to) {

        String sql = WINDOW + """
                succeeded AS (
                    SELECT
                        date_trunc(
                            'week',
                            (cert.downloaded_date AT TIME ZONE 'Asia/Kolkata')
                        )::date AS week_start,
                        COUNT(*) AS total
                    FROM qdsd_downloaded_certificates cert
                    CROSS JOIN window_range w
                    WHERE cert.status = 1
                      AND cert.downloaded_date IS NOT NULL
                      AND cert.downloaded_date >= w.window_start
                      AND cert.downloaded_date < w.window_end
                    GROUP BY 1
                ),
                failed AS (
                    SELECT
                        date_trunc(
                            'week',
                            (l.created_date AT TIME ZONE 'Asia/Kolkata')
                        )::date AS week_start,
                        COUNT(*) AS total
                    FROM qdsd_action_log l
                    JOIN master_qdsd_action a
                        ON a.id = l.action_id
                    CROSS JOIN window_range w
                    WHERE a.action_name = 'DSC Download Failed'
                      AND l.created_date >= w.window_start
                      AND l.created_date < w.window_end
                    GROUP BY 1
                )
                SELECT
                    weeks.week_start,
                    COALESCE(succeeded.total, 0),
                    COALESCE(failed.total, 0)
                FROM weeks
                LEFT JOIN succeeded
                    ON succeeded.week_start = weeks.week_start
                LEFT JOIN failed
                    ON failed.week_start = weeks.week_start
                ORDER BY weeks.week_start
                """;

        return datedQuery(sql, from, to).getResultList();
    }

    public List<Object[]> getWeeklySigning(LocalDate from, LocalDate to) {

        String sql = WINDOW + """
                signed AS (
                    SELECT
                        date_trunc(
                            'week',
                            (sd.signed_date AT TIME ZONE 'Asia/Kolkata')
                        )::date AS week_start,
                        COUNT(*) AS total
                    FROM qdsd_signing_details sd
                    CROSS JOIN window_range w
                    WHERE sd.status = :successStatus
                      AND sd.signed_date IS NOT NULL
                      AND sd.signed_date >= w.window_start
                      AND sd.signed_date < w.window_end
                    GROUP BY 1
                ),
                failed AS (
                    SELECT
                        date_trunc(
                            'week',
                            (COALESCE(sd.updated_date, sd.created_date)
                                AT TIME ZONE 'Asia/Kolkata')
                        )::date AS week_start,
                        COUNT(*) AS total
                    FROM qdsd_signing_details sd
                    CROSS JOIN window_range w
                    WHERE sd.status = :failureStatus
                      AND sd.failure_reason IS NOT NULL
                      AND COALESCE(sd.updated_date, sd.created_date) >= w.window_start
                      AND COALESCE(sd.updated_date, sd.created_date) < w.window_end
                    GROUP BY 1
                )
                SELECT
                    weeks.week_start,
                    COALESCE(signed.total, 0),
                    COALESCE(failed.total, 0)
                FROM weeks
                LEFT JOIN signed
                    ON signed.week_start = weeks.week_start
                LEFT JOIN failed
                    ON failed.week_start = weeks.week_start
                ORDER BY weeks.week_start
                """;

        return datedQuery(sql, from, to)
                .setParameter("successStatus", SigningStatus.SUCCESS.getCode())
                .setParameter("failureStatus", SigningStatus.FAILURE.getCode())
                .getResultList();
    }

    // Current snapshot of mutually exclusive QDSD-status buckets.
    public Object[] getQdsdStatusCounts() {

        // Buckets must sum to total. paired is header-only (pairing dimension).
        String sql = QDSD_STATE + """
                SELECT
                    COUNT(*),
                    COUNT(*) FILTER (WHERE LOWER(TRIM(pairing_status)) = 'paired'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'Ready'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'Waiting for DSC'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'Error'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'Suspended'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'Lost'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'Personalising'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'MANUFACTURING'),
                    COUNT(*) FILTER (WHERE qdsd_status = 'UNASSIGNED'),
                    COUNT(*) FILTER (
                        WHERE qdsd_status NOT IN (
                            'Ready',
                            'Waiting for DSC',
                            'Error',
                            'Suspended',
                            'Lost',
                            'Personalising',
                            'MANUFACTURING',
                            'UNASSIGNED'
                        )
                    )
                FROM qdsd_state
                """;

        return (Object[]) entityManager
                .createNativeQuery(sql)
                .getSingleResult();
    }

    // QDSDs with at least two DSC download failures inside the selected range.
    // Subscriber comes from the pairing that owned each failure.
    public List<Object[]> getRepeatedDownloadFailures(LocalDate from, LocalDate to) {

        String sql = """
                SELECT
                    q.qdsd_id,
                    s.name,
                    s.organization_name,
                    COUNT(*) AS failures,
                    MAX(l.created_date) AS last_attempt
                FROM qdsd_action_log l
                JOIN master_qdsd_action a
                    ON a.id = l.action_id
                JOIN qdsd_details q
                    ON q.id = l.qdsd_id
                LEFT JOIN qdsd_pairing p
                    ON p.id = l.pairing_id
                LEFT JOIN mobile_device_details m
                    ON m.id = COALESCE(l.mobile_device_id, p.mobile_device_id)
                LEFT JOIN subscriber_details s
                    ON s.id = m.subscriber_id
                WHERE a.action_name = 'DSC Download Failed'
                  AND l.created_date >= (
                      CAST(CAST(:fromDate AS date) AS timestamp)
                          AT TIME ZONE 'Asia/Kolkata'
                  )
                  AND l.created_date < (
                      CAST((CAST(:toDate AS date) + 1) AS timestamp)
                          AT TIME ZONE 'Asia/Kolkata'
                  )
                GROUP BY q.id, q.qdsd_id, s.name, s.organization_name
                HAVING COUNT(*) >= 2
                ORDER BY failures DESC, last_attempt DESC
                LIMIT 5
                """;

        return datedQuery(sql, from, to).getResultList();
    }

    // Waiting for DSC whose current pairing started more than 7 days ago.
    public List<Object[]> getWaitingOverSevenDays() {

        String sql = QDSD_STATE + """
                , waiting AS (
                    SELECT
                        qdsd_id,
                        subscriber_name,
                        paired_at
                    FROM qdsd_state
                    WHERE qdsd_status = 'Waiting for DSC'
                      AND paired_at IS NOT NULL
                      AND paired_at < NOW() - INTERVAL '7 days'
                )
                SELECT
                    COUNT(*) OVER () AS total,
                    qdsd_id,
                    subscriber_name,
                    paired_at
                FROM waiting
                ORDER BY paired_at ASC
                LIMIT 1
                """;

        return entityManager
                .createNativeQuery(sql)
                .getResultList();
    }

    public List<Object[]> getExpiredSigningDocuments(LocalDate from, LocalDate to) {

        String sql = """
                SELECT
                    qs.doc_name,
                    COUNT(*) AS total
                FROM qdsd_signing_details qs
                WHERE qs.status = :expiredStatus
                  AND COALESCE(qs.updated_date, qs.expires_at, qs.created_date) >= (
                      CAST(CAST(:fromDate AS date) AS timestamp)
                          AT TIME ZONE 'Asia/Kolkata'
                  )
                  AND COALESCE(qs.updated_date, qs.expires_at, qs.created_date) < (
                      CAST((CAST(:toDate AS date) + 1) AS timestamp)
                          AT TIME ZONE 'Asia/Kolkata'
                  )
                GROUP BY qs.doc_name
                ORDER BY total DESC, qs.doc_name ASC NULLS LAST
                """;

        return datedQuery(sql, from, to)
                .setParameter("expiredStatus", SigningStatus.EXPIRED.getCode())
                .getResultList();
    }

    private Query datedQuery(String sql, LocalDate from, LocalDate to) {
        return entityManager
                .createNativeQuery(sql)
                .setParameter("fromDate", from.toString())
                .setParameter("toDate", to.toString());
    }
}
