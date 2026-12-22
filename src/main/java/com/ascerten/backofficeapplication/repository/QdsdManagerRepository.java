package com.ascerten.backofficeapplication.repository;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.ascerten.backofficeapplication.util.PairingActivityLabel;

import java.util.List;

@Repository
public class QdsdManagerRepository {

    @PersistenceContext
    private EntityManager entityManager;

    // Current open pairing = qdsd_pairing row for this QDSD matching
    // qdsd_details.binding_no + mobile_device_id with closed_date IS NULL
    // (ux_qdsd_pairing_qdsd_binding is unique on qdsd_id, binding_no).
    private static final String CURRENT_PAIRING = """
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
            """;

    // Live-state rows must belong to the current pairing.
    // Null pairing_id legacy rows are allowed only if they fall on/after the
    // current pairing start and no pairing-scoped row exists yet.
    private static final String LIVE_CERT = """
            LEFT JOIN LATERAL (
                SELECT
                    c.status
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
            """;

    private static final String LIVE_DSC_ACTION = """
            LEFT JOIN LATERAL (
                SELECT
                    a.action_name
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
            """;

    // Schema-aligned derived status:
    // pairing column = master_qdsd_status; lifecycle = qdsd_details.lifecycle;
    // Ready / Waiting for DSC / Error require Paired + open qdsd_pairing
    // (DSC/cert/action rows are pairing-scoped via pairing_id).
    // Not Paired → raw lifecycle only (never Ready / Waiting / Error).
    private static final String QDSD_STATUS_CASE = """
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
                END
            """;

    // Fetch QDSD Manager list (Serial Number in UI = q.qdsd_id).
    public List<Object[]> getQdsdList() {

        String sql =
                """
                SELECT
                    q.id,
                    q.qdsd_id,
                    s.name AS assigned_user,
                    s.organization_name,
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

                    CASE
                        WHEN LOWER(TRIM(ms.status)) <> 'paired'
                          OR q.mobile_device_id IS NULL
                          OR s.id IS NULL
                          OR EXISTS (
                            SELECT 1
                            FROM qdsd_mobile_registration pending_pairing
                            WHERE pending_pairing.qdsd_id = q.id
                              AND pending_pairing.status IN (4, 8, 9)
                          )
                            THEN 'Pending'
                        WHEN cert.status = 1 THEN 'Downloaded'
                        WHEN latest_action.action_name = 'DSC Download Failed'
                            THEN 'Download Failed'
                        ELSE 'Pending'
                    END AS download_status,
                """
                + QDSD_STATUS_CASE
                + """
                 AS qdsd_status,

                    TO_CHAR(
                        last_login.last_activity_at AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS last_activity_at,

                    CAST(
                        last_login.last_activity_at AT TIME ZONE 'Asia/Kolkata'
                        AS date
                    ) AS last_activity_date

                FROM qdsd_details q

                JOIN master_qdsd_status ms
                    ON ms.id = q.status
                """
                + CURRENT_PAIRING
                + """
                LEFT JOIN mobile_device_details m
                    ON m.id = current_pairing.mobile_device_id

                LEFT JOIN subscriber_details s
                    ON s.id = m.subscriber_id
                """
                + LIVE_CERT
                + LIVE_DSC_ACTION
                + """
                LEFT JOIN LATERAL (
                    SELECT MAX(used_at) AS last_activity_at
                    FROM (
                        SELECT login.logged_in_at AS used_at
                        FROM qdsd_login login
                        WHERE login.qdsd_id = q.id
                          AND login.logged_in_at IS NOT NULL
                        UNION ALL
                        SELECT sd.signed_date
                        FROM qdsd_signing_details sd
                        WHERE sd.qdsd_id = q.id
                          AND sd.signed_date IS NOT NULL
                        UNION ALL
                        SELECT l.created_date
                        FROM qdsd_action_log l
                        JOIN master_qdsd_action a
                            ON a.id = l.action_id
                        WHERE l.qdsd_id = q.id
                          AND a.action_name IN (
                              'QDSD Logged In',
                              'Document Signed',
                              'Signing Started',
                              'DSC Installed'
                          )
                    ) used
                ) last_login ON TRUE

                ORDER BY q.id DESC
                """;

        return entityManager
                .createNativeQuery(sql)
                .getResultList();
    }


    public List<String> getActivePairingStatuses() {

        String sql = """
            SELECT ms.status
            FROM master_qdsd_status ms
            WHERE ms.active = 1
              AND LOWER(TRIM(ms.status)) IN (
                  'not paired',
                  'paired',
                  'suspended',
                  'lost',
                  'personalising'
              )
            ORDER BY ms.id
            """;

        List<?> results = entityManager
                .createNativeQuery(sql)
                .getResultList();

        return results.stream()
                .map(String::valueOf)
                .toList();
    }


    public Object[] getQdsdDetailsById(Long id) {

        String sql =
                """
                SELECT
                    q.id,
                    q.qdsd_id,

                    TO_CHAR(
                        q.created_date AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS created_date,

                    TO_CHAR(
                        q.updated_date AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS updated_date,

                    CAST(q.created_ip AS varchar),
                    q.lifecycle,
                    CAST(q.firmware_version AS varchar),
                    CAST(q.binding_no AS varchar),
                    CAST(q.policy_no_in_force AS varchar),
                    CAST(q.keygen_counter AS varchar),
                    CAST(q.sign_counter AS varchar),
                    CAST(q.session_logged_in AS varchar),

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

                    m.device_id,
                    m.device_model,
                    m.device_version,
                    m.app_version,

                    TO_CHAR(
                        m.created_date AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS device_registered_date,

                    s.name AS assigned_user,
                    s.email_id,
                    s.mobile_e164,
                    s.organization_name,

                    registration.requester_name,
                    registration.organization AS registration_organization,
                    registration.requested_hostname,
                    CAST(registration.status AS varchar) AS registration_status,

                    TO_CHAR(
                        registration.created_date AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS pairing_requested_date,

                    TO_CHAR(
                        registration.expires_at AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS pairing_expiry_date,

                    cert_details.serial_number,
                    cert_details.certificate_type,
                    CAST(cert_details.status AS varchar) AS certificate_status,

                    TO_CHAR(
                        cert_details.downloaded_date AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS downloaded_date,

                    cert_details.downloaded_os,

                    TO_CHAR(
                        cert_details.valid_from AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS valid_from,

                    TO_CHAR(
                        cert_details.valid_to AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS valid_to,

                    cert_details.issuer_name,
                    cert_details.subscriber_name,
                    CAST(cert_details.key_slot AS varchar),
                    CAST(cert_details.keygen_seq AS varchar),

                    CASE
                        WHEN LOWER(TRIM(ms.status)) <> 'paired'
                          OR q.mobile_device_id IS NULL
                          OR s.id IS NULL
                          OR EXISTS (
                            SELECT 1
                            FROM qdsd_mobile_registration pending_pairing
                            WHERE pending_pairing.qdsd_id = q.id
                              AND pending_pairing.status IN (4, 8, 9)
                          )
                            THEN 'Pending'
                        WHEN cert.status = 1 THEN 'Downloaded'
                        WHEN latest_action.action_name = 'DSC Download Failed'
                            THEN 'Download Failed'
                        ELSE 'Pending'
                    END AS download_status,
                """
                + QDSD_STATUS_CASE
                + """
                 AS qdsd_status,

                    TO_CHAR(
                        last_login.last_activity_at AT TIME ZONE 'Asia/Kolkata',
                        'DD Mon YYYY, HH12:MI AM'
                    ) AS last_used

                FROM qdsd_details q

                JOIN master_qdsd_status ms
                    ON ms.id = q.status
                """
                + CURRENT_PAIRING
                + """
                LEFT JOIN mobile_device_details m
                    ON m.id = current_pairing.mobile_device_id

                LEFT JOIN subscriber_details s
                    ON s.id = m.subscriber_id

                LEFT JOIN LATERAL (
                    SELECT
                        r.requester_name,
                        r.organization,
                        r.requested_hostname,
                        r.status,
                        r.created_date,
                        r.expires_at
                    FROM qdsd_mobile_registration r
                    WHERE r.qdsd_id = q.id
                      AND (
                          (current_pairing.mobile_device_id IS NOT NULL
                              AND r.mobile_device_id = current_pairing.mobile_device_id)
                          OR (current_pairing.id IS NULL
                              AND q.mobile_device_id IS NULL)
                      )
                    ORDER BY r.created_date DESC NULLS LAST, r.id DESC
                    LIMIT 1
                ) registration ON TRUE
                """
                + LIVE_CERT
                + """
                LEFT JOIN LATERAL (
                    SELECT
                        c.serial_number,
                        c.certificate_type,
                        c.status,
                        c.downloaded_date,
                        c.downloaded_os,
                        c.valid_from,
                        c.valid_to,
                        c.issuer_name,
                        c.subscriber_name,
                        c.key_slot,
                        c.keygen_seq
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
                ) cert_details ON TRUE
                """
                + LIVE_DSC_ACTION
                + """
                LEFT JOIN LATERAL (
                    SELECT MAX(used_at) AS last_activity_at
                    FROM (
                        SELECT login.logged_in_at AS used_at
                        FROM qdsd_login login
                        WHERE login.qdsd_id = q.id
                          AND login.logged_in_at IS NOT NULL
                        UNION ALL
                        SELECT sd.signed_date
                        FROM qdsd_signing_details sd
                        WHERE sd.qdsd_id = q.id
                          AND sd.signed_date IS NOT NULL
                        UNION ALL
                        SELECT l.created_date
                        FROM qdsd_action_log l
                        JOIN master_qdsd_action a
                            ON a.id = l.action_id
                        WHERE l.qdsd_id = q.id
                          AND a.action_name IN (
                              'QDSD Logged In',
                              'Document Signed',
                              'Signing Started',
                              'DSC Installed'
                          )
                    ) used
                ) last_login ON TRUE

                WHERE q.id = :id
                """;

        List<?> results = entityManager
                .createNativeQuery(sql)
                .setParameter("id", id)
                .getResultList();

        if (results.isEmpty()) {
            return null;
        }

        return (Object[]) results.get(0);
    }


    // Download history across pairings; attempts reset per pairing/mobile group.
    // Command metadata is limited to the current attempt window.
    public List<Object[]> getDownloadHistoryByQdsdId(Long qdsdId) {

        String sql = """
            WITH download_events AS (

                SELECT
                    l.id,
                    l.qdsd_id,
                    l.pairing_id,
                    l.mobile_device_id,
                    l.created_date,
                    a.action_name,
                    CASE
                        WHEN l.pairing_id IS NOT NULL
                            THEN 'p:' || l.pairing_id::text
                        WHEN l.mobile_device_id IS NOT NULL
                            THEN 'm:' || l.mobile_device_id::text
                        ELSE 'e:' || l.id::text
                    END AS attempt_group,

                    LAG(a.action_name) OVER (
                        PARTITION BY
                            l.qdsd_id,
                            CASE
                                WHEN l.pairing_id IS NOT NULL
                                    THEN 'p:' || l.pairing_id::text
                                WHEN l.mobile_device_id IS NOT NULL
                                    THEN 'm:' || l.mobile_device_id::text
                                ELSE 'e:' || l.id::text
                            END
                        ORDER BY l.created_date ASC, l.id ASC
                    ) AS previous_action

                FROM qdsd_action_log l

                JOIN master_qdsd_action a
                    ON a.id = l.action_id

                WHERE l.qdsd_id = :qdsdId
                  AND a.action_name IN (
                      'DSC Download Approval Requested',
                      'DSC Download Approved',
                      'DSC Download Declined',
                      'DSC Download Started',
                      'Signing Key Generated',
                      'DSC Installed',
                      'DSC Download Failed',
                      'DSC Download Approval Expired',
                      'DSC Download Cancelled',
                      'DSC Pre-approval Cancelled',
                      'DSC Removal Declined',
                      'DSC Removal Expired'
                  )
            ),

            numbered_events AS (

                SELECT
                    id,
                    qdsd_id,
                    pairing_id,
                    mobile_device_id,
                    created_date,
                    action_name,
                    attempt_group,

                    SUM(
                        CASE
                            WHEN previous_action IS NULL THEN 1
                            WHEN action_name = 'DSC Download Approval Requested' THEN 1
                            WHEN action_name = 'DSC Download Started'
                                 AND previous_action NOT IN (
                                     'DSC Download Approval Requested',
                                     'DSC Download Approved'
                                 ) THEN 1
                            ELSE 0
                        END
                    ) OVER (
                        PARTITION BY qdsd_id, attempt_group
                        ORDER BY created_date ASC, id ASC
                    ) AS attempt_number

                FROM download_events
            ),

            bounded_events AS (

                SELECT
                    id,
                    qdsd_id,
                    pairing_id,
                    mobile_device_id,
                    created_date,
                    action_name,
                    attempt_group,
                    attempt_number,
                    MIN(created_date) OVER (
                        PARTITION BY qdsd_id, attempt_group, attempt_number
                    ) AS attempt_start
                FROM numbered_events
            )

            SELECT
                e.id,

                TO_CHAR(
                    e.created_date AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS created_date,

                e.action_name AS status,

                COALESCE(
                    attempt.ca_name,
                    attempt_cert.issuer_name,
                    installed_cert.issuer_name
                ) AS ca_name,

                COALESCE(
                    attempt_cert.subscriber_name,
                    installed_cert.subscriber_name,
                    attempt.requester_name
                ) AS downloaded_by,

                e.attempt_number,

                CASE
                    WHEN e.action_name IN (
                        'DSC Download Failed',
                        'DSC Download Declined',
                        'DSC Download Approval Expired',
                        'DSC Download Cancelled',
                        'DSC Pre-approval Cancelled',
                        'DSC Removal Declined',
                        'DSC Removal Expired'
                    )
                        THEN attempt.failure_reason
                END AS error_details

            FROM bounded_events e

            LEFT JOIN LATERAL (
                SELECT
                    NULLIF((regexp_match(fields.envelope_text, '(^|\\n)ca_name=([^\\n]*)'))[2], '')
                        AS ca_name,
                    NULLIF((regexp_match(fields.envelope_text, '(^|\\n)requester_name=([^\\n]*)'))[2], '')
                        AS requester_name,
                    NULLIF((regexp_match(fields.envelope_text, '(^|\\n)failure_reason=([^\\n]*)'))[2], '')
                        AS failure_reason,
                    NULLIF((regexp_match(fields.envelope_text, '(^|\\n)certificate_id=([0-9]+)'))[2], '')
                        AS certificate_id
                FROM qdsd_command c
                CROSS JOIN LATERAL (
                    SELECT convert_from(c.envelope, 'UTF8') AS envelope_text
                ) fields
                WHERE c.qdsd_id = e.qdsd_id
                  AND c.kind = 'DSC'
                  AND c.created_date >= e.attempt_start
                  AND c.created_date <= e.created_date
                  AND (
                      (e.pairing_id IS NOT NULL AND c.pairing_id = e.pairing_id)
                      OR (e.pairing_id IS NULL AND (c.pairing_id IS NULL OR c.pairing_id IS NOT NULL))
                  )
                ORDER BY
                    CASE
                        WHEN e.pairing_id IS NOT NULL AND c.pairing_id = e.pairing_id THEN 0
                        WHEN c.pairing_id IS NULL THEN 1
                        ELSE 2
                    END,
                    c.created_date DESC,
                    c.id DESC
                LIMIT 1
            ) attempt ON TRUE

            LEFT JOIN qdsd_downloaded_certificates attempt_cert
                ON attempt_cert.id = CAST(attempt.certificate_id AS bigint)
               AND attempt_cert.qdsd_id = e.qdsd_id

            LEFT JOIN LATERAL (
                SELECT
                    c.issuer_name,
                    c.subscriber_name
                FROM qdsd_downloaded_certificates c
                WHERE c.qdsd_id = e.qdsd_id
                  AND c.downloaded_date IS NOT NULL
                  AND c.downloaded_date >= e.attempt_start
                  AND c.downloaded_date <= e.created_date
                  AND (
                      (e.pairing_id IS NOT NULL AND c.pairing_id = e.pairing_id)
                      OR e.pairing_id IS NULL
                  )
                ORDER BY
                    CASE
                        WHEN e.pairing_id IS NOT NULL AND c.pairing_id = e.pairing_id THEN 0
                        ELSE 1
                    END,
                    c.downloaded_date DESC,
                    c.id DESC
                LIMIT 1
            ) installed_cert ON e.action_name = 'DSC Installed'

            ORDER BY
                e.created_date DESC,
                e.id DESC
            """;

        return entityManager
                .createNativeQuery(sql)
                .setParameter("qdsdId", qdsdId)
                .getResultList();
    }


    // Signing history uses the stored master action name for each signing step.
    public List<Object[]> getSigningHistoryByQdsdId(Long qdsdId) {

        String sql = """
            SELECT
                l.id,

                TO_CHAR(
                    l.created_date AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS signed_at,

                signing.doc_name AS document,
                a.action_name AS status,
                signing.requester_name AS signed_by,
                CASE
                    WHEN a.action_name IN (
                        'Signing Declined',
                        'Signing Failed',
                        'Signing Approval Expired'
                    )
                    THEN COALESCE(signing.failure_reason, signing.approval_remarks)
                END AS error_details,
                l.created_date AS sort_at

            FROM qdsd_action_log l

            JOIN master_qdsd_action a
                ON a.id = l.action_id

            LEFT JOIN LATERAL (
                SELECT
                    qs.doc_name,
                    qs.requester_name,
                    qs.failure_reason,
                    qs.approval_remarks
                FROM qdsd_signing_details qs
                WHERE qs.qdsd_id = l.qdsd_id
                  AND l.transaction_id IS NOT NULL
                  AND qs.transaction_id = l.transaction_id
                ORDER BY qs.created_date DESC, qs.id DESC
                LIMIT 1
            ) signing ON TRUE

            WHERE l.qdsd_id = :qdsdId
              AND a.action_name IN (
                  'Signing Approval Requested',
                  'Signing Approved',
                  'Signing Declined',
                  'Signing Started',
                  'Document Signed',
                  'Signing Failed',
                  'Signing Approval Expired'
              )

            ORDER BY
                l.created_date DESC,
                l.id DESC
            """;

        return entityManager
                .createNativeQuery(sql)
                .setParameter("qdsdId", qdsdId)
                .getResultList();
    }


    // Error logs: DSC reason from command in pairing scope; signing reason only by transaction_id.
    // Error Logs — same negative outcomes as Reports → Failure Report / Activity History failures.
    public List<Object[]> getErrorLogsByQdsdId(Long qdsdId) {

        String sql = """
            SELECT
                l.id,

                TO_CHAR(
                    l.created_date AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS created_date,

                """
                + PairingActivityLabel.ACTION_LOG
                + """
                 AS status,
                COALESCE(
                    NULLIF(BTRIM(signing.requester_name), ''),
                    NULLIF(BTRIM(s.name), '')
                ) AS actor,
                COALESCE(
                    NULLIF(BTRIM(signing.doc_name), ''),
                    dsc.ca_name
                ) AS file_name,
                COALESCE(
                    CASE
                        WHEN a.action_name = 'DSC Download Failed'
                            THEN dsc.failure_reason
                        WHEN a.action_name IN (
                                'Signing Failed',
                                'Signing Declined',
                                'Signing Approval Expired',
                                'Signing Request Expired'
                            )
                            THEN COALESCE(signing.failure_reason, signing.approval_remarks)
                    END,
                    NULLIF(BTRIM(l.host_details), ''),
                    related_host.host_details,
                    NULLIF(BTRIM(signing.requested_hostname), '')
                ) AS error_details,
                l.created_date AS sort_at

            FROM qdsd_action_log l

            JOIN master_qdsd_action a
                ON a.id = l.action_id

            LEFT JOIN qdsd_pairing p
                ON p.id = l.pairing_id

            LEFT JOIN mobile_device_details m
                ON m.id = COALESCE(l.mobile_device_id, p.mobile_device_id)

            LEFT JOIN subscriber_details s
                ON s.id = m.subscriber_id

            LEFT JOIN LATERAL (
                SELECT
                    NULLIF((regexp_match(convert_from(c.envelope, 'UTF8'), '(^|\\n)ca_name=([^\\n]*)'))[2], '')
                        AS ca_name,
                    NULLIF(
                        (regexp_match(
                            convert_from(c.envelope, 'UTF8'),
                            '(^|\\n)failure_reason=([^\\n]*)'
                        ))[2],
                        ''
                    ) AS failure_reason
                FROM qdsd_command c
                WHERE c.qdsd_id = l.qdsd_id
                  AND c.kind = 'DSC'
                  AND c.created_date <= l.created_date
                  AND (
                      l.pairing_id IS NULL
                      OR c.pairing_id = l.pairing_id
                      OR c.pairing_id IS NULL
                  )
                ORDER BY
                    CASE
                        WHEN l.pairing_id IS NOT NULL AND c.pairing_id = l.pairing_id THEN 0
                        WHEN c.pairing_id IS NULL THEN 1
                        ELSE 2
                    END,
                    c.created_date DESC,
                    c.id DESC
                LIMIT 1
            ) dsc ON a.action_name LIKE 'DSC %'

            LEFT JOIN LATERAL (
                SELECT
                    qs.requester_name,
                    qs.doc_name,
                    qs.failure_reason,
                    qs.approval_remarks,
                    qs.requested_hostname
                FROM qdsd_signing_details qs
                WHERE qs.qdsd_id = l.qdsd_id
                  AND l.transaction_id IS NOT NULL
                  AND qs.transaction_id = l.transaction_id
                ORDER BY qs.created_date DESC, qs.id DESC
                LIMIT 1
            ) signing ON (
                a.action_name LIKE 'Signing %'
                OR a.action_name = 'Document Signed'
            )

            LEFT JOIN LATERAL (
                SELECT COALESCE(
                    (
                        SELECT BTRIM(other.host_details)
                        FROM qdsd_action_log other
                        WHERE other.qdsd_id = l.qdsd_id
                          AND other.id <> l.id
                          AND NULLIF(BTRIM(other.host_details), '') IS NOT NULL
                          AND ABS(EXTRACT(EPOCH FROM (other.created_date - l.created_date))) <= 1800
                          AND (
                              (l.transaction_id IS NOT NULL AND other.transaction_id = l.transaction_id)
                              OR (l.pairing_id IS NOT NULL AND other.pairing_id = l.pairing_id)
                              OR (
                                  l.pairing_id IS NULL
                                  AND l.mobile_device_id IS NOT NULL
                                  AND other.mobile_device_id = l.mobile_device_id
                              )
                          )
                        ORDER BY
                            CASE
                                WHEN l.transaction_id IS NOT NULL AND other.transaction_id = l.transaction_id THEN 0
                                ELSE 1
                            END,
                            ABS(EXTRACT(EPOCH FROM (other.created_date - l.created_date))),
                            other.id DESC
                        LIMIT 1
                    ),
                    (
                        SELECT MIN(BTRIM(other.host_details))
                        FROM qdsd_action_log other
                        WHERE other.qdsd_id = l.qdsd_id
                          AND other.id <> l.id
                          AND NULLIF(BTRIM(other.host_details), '') IS NOT NULL
                          AND (
                              (l.transaction_id IS NOT NULL AND other.transaction_id = l.transaction_id)
                              OR (l.pairing_id IS NOT NULL AND other.pairing_id = l.pairing_id)
                              OR (
                                  l.pairing_id IS NULL
                                  AND l.mobile_device_id IS NOT NULL
                                  AND other.mobile_device_id = l.mobile_device_id
                              )
                          )
                        HAVING COUNT(DISTINCT BTRIM(other.host_details)) = 1
                    )
                ) AS host_details
            ) related_host ON NULLIF(BTRIM(l.host_details), '') IS NULL

            WHERE l.qdsd_id = :qdsdId
              AND a.action_name IN (
                  'Pairing Failed',
                  'Pairing Request Expired',
                  'Pairing Declined',
                  'Pairing Cancelled',
                  'QDSD Login Declined',
                  'Login Request Expired',
                  'DSC Download Failed',
                  'DSC Download Declined',
                  'DSC Download Approval Expired',
                  'DSC Download Cancelled',
                  'DSC Pre-approval Cancelled',
                  'DSC Removal Declined',
                  'DSC Removal Expired',
                  'Signing Declined',
                  'Signing Failed',
                  'Signing Approval Expired',
                  'Signing Request Expired'
              )

            ORDER BY
                l.created_date DESC,
                l.id DESC
            """;

        return entityManager
                .createNativeQuery(sql)
                .setParameter("qdsdId", qdsdId)
                .getResultList();
    }


    public List<Object[]> getActivityHistoryByQdsdId(Long qdsdId) {

        String sql = """
            SELECT
                l.id,

                TO_CHAR(
                    l.created_date AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS created_date,

                """
                + PairingActivityLabel.ACTION_LOG
                + """
                 AS activity,
                COALESCE(
                    NULLIF(BTRIM(signing.requester_name), ''),
                    NULLIF(BTRIM(s.name), '')
                ) AS actor,
                COALESCE(
                    NULLIF(BTRIM(signing.doc_name), ''),
                    dsc.ca_name
                ) AS file_name,
                CAST(NULL AS varchar) AS attempt,
                CASE
                    WHEN a.action_name IN (
                        'Pairing Failed',
                        'Pairing Request Expired',
                        'Pairing Declined',
                        'Pairing Cancelled',
                        'QDSD Login Declined',
                        'Login Request Expired',
                        'DSC Download Failed',
                        'DSC Download Declined',
                        'DSC Download Approval Expired',
                        'DSC Download Cancelled',
                        'DSC Pre-approval Cancelled',
                        'DSC Removal Declined',
                        'DSC Removal Expired',
                        'Signing Declined',
                        'Signing Failed',
                        'Signing Approval Expired',
                        'Signing Request Expired'
                    )
                    THEN COALESCE(
                        CASE
                            WHEN a.action_name = 'DSC Download Failed'
                                THEN dsc.failure_reason
                            WHEN a.action_name IN (
                                    'Signing Failed',
                                    'Signing Declined',
                                    'Signing Approval Expired',
                                    'Signing Request Expired'
                                )
                                THEN COALESCE(signing.failure_reason, signing.approval_remarks)
                        END,
                        NULLIF(BTRIM(l.host_details), '')
                    )
                END AS error_details,
                l.created_date AS sort_at

            FROM qdsd_action_log l

            JOIN master_qdsd_action a
                ON a.id = l.action_id

            LEFT JOIN qdsd_pairing p
                ON p.id = l.pairing_id

            LEFT JOIN mobile_device_details m
                ON m.id = COALESCE(l.mobile_device_id, p.mobile_device_id)

            LEFT JOIN subscriber_details s
                ON s.id = m.subscriber_id

            LEFT JOIN LATERAL (
                SELECT
                    qs.requester_name,
                    qs.doc_name,
                    qs.failure_reason,
                    qs.approval_remarks
                FROM qdsd_signing_details qs
                WHERE qs.qdsd_id = l.qdsd_id
                  AND l.transaction_id IS NOT NULL
                  AND qs.transaction_id = l.transaction_id
                ORDER BY qs.created_date DESC, qs.id DESC
                LIMIT 1
            ) signing ON TRUE

            LEFT JOIN LATERAL (
                SELECT
                    NULLIF((regexp_match(convert_from(c.envelope, 'UTF8'), '(^|\\n)ca_name=([^\\n]*)'))[2], '')
                        AS ca_name,
                    NULLIF((regexp_match(convert_from(c.envelope, 'UTF8'), '(^|\\n)failure_reason=([^\\n]*)'))[2], '')
                        AS failure_reason
                FROM qdsd_command c
                WHERE c.qdsd_id = l.qdsd_id
                  AND c.kind = 'DSC'
                  AND c.created_date <= l.created_date
                  AND (
                      l.pairing_id IS NULL
                      OR c.pairing_id = l.pairing_id
                      OR c.pairing_id IS NULL
                  )
                ORDER BY
                    CASE
                        WHEN l.pairing_id IS NOT NULL AND c.pairing_id = l.pairing_id THEN 0
                        WHEN c.pairing_id IS NULL THEN 1
                        ELSE 2
                    END,
                    c.created_date DESC,
                    c.id DESC
                LIMIT 1
            ) dsc ON (
                a.action_name LIKE 'DSC %'
                OR a.action_name = 'Signing Key Generated'
            )

            WHERE l.qdsd_id = :qdsdId

            ORDER BY
                l.created_date DESC,
                l.id DESC
            """;

        return entityManager
                .createNativeQuery(sql)
                .setParameter("qdsdId", qdsdId)
                .getResultList();
    }

    public List<Object[]> getOrphanExpiredSignings(Long qdsdId) {

        String sql = """
            SELECT
                qs.id,
                TO_CHAR(
                    COALESCE(qs.updated_date, qs.expires_at, qs.created_date)
                        AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS created_date,
                'Signing Approval Expired' AS activity,
                qs.requester_name AS actor,
                qs.doc_name AS file_name,
                CAST(NULL AS varchar) AS attempt,
                qs.failure_reason AS error_details,
                COALESCE(qs.updated_date, qs.expires_at, qs.created_date) AS sort_at
            FROM qdsd_signing_details qs
            WHERE qs.qdsd_id = :qdsdId
              AND qs.status = 25
              AND NOT EXISTS (
                  SELECT 1
                  FROM qdsd_action_log l
                  JOIN master_qdsd_action a
                      ON a.id = l.action_id
                  WHERE l.qdsd_id = qs.qdsd_id
                    AND l.transaction_id IS NOT NULL
                    AND l.transaction_id = qs.transaction_id
                    AND a.action_name IN (
                        'Signing Approval Expired',
                        'Signing Request Expired'
                    )
              )
            ORDER BY
                COALESCE(qs.updated_date, qs.expires_at, qs.created_date) DESC,
                qs.id DESC
            """;

        return entityManager
                .createNativeQuery(sql)
                .setParameter("qdsdId", qdsdId)
                .getResultList();
    }

    public Object[] getQdsdStatusRow(Long id) {
        List<?> results = entityManager
                .createNativeQuery("""
                    SELECT
                        q.id,
                        ms.status,
                        q.mobile_device_id,
                        current_pairing.id
                    FROM qdsd_details q
                    JOIN master_qdsd_status ms
                        ON ms.id = q.status
                    LEFT JOIN LATERAL (
                        SELECT p.id
                        FROM qdsd_pairing p
                        WHERE p.qdsd_id = q.id
                          AND p.closed_date IS NULL
                          AND q.mobile_device_id IS NOT NULL
                          AND p.mobile_device_id = q.mobile_device_id
                          AND p.binding_no = q.binding_no
                        ORDER BY p.created_date DESC NULLS LAST, p.id DESC
                        LIMIT 1
                    ) current_pairing ON TRUE
                    WHERE q.id = :id
                    """)
                .setParameter("id", id)
                .getResultList();
        if (results.isEmpty()) {
            return null;
        }
        return (Object[]) results.get(0);
    }

    @Transactional
    public int updateQdsdStatus(Long id, short statusId) {
        return entityManager
                .createNativeQuery("""
                    UPDATE qdsd_details
                    SET status = :statusId,
                        updated_date = NOW()
                    WHERE id = :id
                    """)
                .setParameter("statusId", statusId)
                .setParameter("id", id)
                .executeUpdate();
    }

}
