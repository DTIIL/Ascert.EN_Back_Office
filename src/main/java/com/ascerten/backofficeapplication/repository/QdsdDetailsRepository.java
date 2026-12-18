package com.ascerten.backofficeapplication.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import com.ascerten.backofficeapplication.dto.ReportRowProjection;
import com.ascerten.backofficeapplication.dto.QdsdReportProjection;
import com.ascerten.backofficeapplication.entity.QdsdDetails;
import com.ascerten.backofficeapplication.util.PairingActivityLabel;

@Repository
public interface QdsdDetailsRepository
        extends JpaRepository<QdsdDetails, Long> {

    @EntityGraph(attributePaths = {"status"})
    List<QdsdDetails> findAllByOrderByCreatedDateDesc();

    @EntityGraph(attributePaths = {"status"})
    Optional<QdsdDetails> findByQdsdId(String qdsdId);


    // Provisioning Report — live QDSD inventory.
    // Device/phone and pairing status are current pointers on qdsd_details.
    @Query(value = """
            SELECT
                qd.id AS "qdsdRecordId",
                qd.qdsd_id AS "qdsdId",
                md.device_id AS "deviceId",
                md.device_model AS "deviceModel",
                qd.lifecycle AS "lifecycle",
                CASE
                    WHEN LOWER(TRIM(mqs.status)) IN ('paired', 'not paired')
                     AND EXISTS (
                        SELECT 1
                        FROM public.qdsd_mobile_registration pending_pairing
                        WHERE pending_pairing.qdsd_id = qd.id
                          AND pending_pairing.status IN (4, 8, 9)
                     )
                    THEN 'Not Paired'
                    ELSE mqs.status
                END AS "qdsdStatus",
                TO_CHAR(
                    COALESCE(qd.updated_date, qd.created_date)
                        AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS "lastUpdate"
            FROM public.qdsd_details qd
            LEFT JOIN public.mobile_device_details md
                ON qd.mobile_device_id = md.id
            LEFT JOIN public.master_qdsd_status mqs
                ON qd.status = mqs.id
            ORDER BY qd.created_date DESC
            """, nativeQuery = true)
    List<QdsdReportProjection> findQdsdReport();


    // QDSD Usage / Audit Report — historical actions.
    // Device ID only from the action's own mobile/pairing (never current QDSD phone).
    // Signing Approval Expired often updates qdsd_signing_details.status = 25 without
    // a matching action-log row; include those so expiry appears after Approval Requested.
    @Query(value = """
        SELECT
            usage."recordId",
            usage."qdsdId",
            usage."deviceId",
            usage."deviceModel",
            usage."actionName",
            usage."eventDate",
            usage."status",
            usage."subscriberName",
            usage."organization",
            usage."serialNumber",
            usage."certificateType",
            usage."transactionId",
            usage."documentName",
            usage."signingPlatform",
            usage."signedDate",
            usage."failureReason"
        FROM (
            SELECT
                al.id AS "recordId",
                qd.qdsd_id AS "qdsdId",
                md.device_id AS "deviceId",
                md.device_model AS "deviceModel",
                """
                + PairingActivityLabel.REPORT
                + """
                 AS "actionName",
                TO_CHAR(
                    al.created_date AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS "eventDate",
                NULL::varchar AS "status",
                NULL::varchar AS "subscriberName",
                NULL::varchar AS "organization",
                NULL::varchar AS "serialNumber",
                NULL::varchar AS "certificateType",
                NULL::varchar AS "transactionId",
                NULL::varchar AS "documentName",
                NULL::varchar AS "signingPlatform",
                NULL::varchar AS "signedDate",
                NULL::varchar AS "failureReason",
                al.created_date AS sort_date
            FROM public.qdsd_action_log al
            JOIN public.master_qdsd_action mqa
                ON al.action_id = mqa.id
            LEFT JOIN public.qdsd_details qd
                ON al.qdsd_id = qd.id
            LEFT JOIN public.qdsd_pairing p
                ON p.id = al.pairing_id
            LEFT JOIN public.mobile_device_details md
                ON md.id = COALESCE(al.mobile_device_id, p.mobile_device_id)

            UNION ALL

            SELECT
                qs.id AS "recordId",
                qd.qdsd_id AS "qdsdId",
                md.device_id AS "deviceId",
                md.device_model AS "deviceModel",
                'Signing Approval Expired'::varchar AS "actionName",
                TO_CHAR(
                    COALESCE(qs.updated_date, qs.expires_at, qs.created_date)
                        AT TIME ZONE 'Asia/Kolkata',
                    'DD Mon YYYY, HH12:MI AM'
                ) AS "eventDate",
                NULL::varchar AS "status",
                qs.requester_name AS "subscriberName",
                COALESCE(NULLIF(BTRIM(qs.organization), ''), sd.organization_name) AS "organization",
                NULL::varchar AS "serialNumber",
                NULL::varchar AS "certificateType",
                qs.transaction_id AS "transactionId",
                qs.doc_name AS "documentName",
                qs.signing_platform AS "signingPlatform",
                NULL::varchar AS "signedDate",
                NULL::varchar AS "failureReason",
                COALESCE(qs.updated_date, qs.expires_at, qs.created_date) AS sort_date
            FROM public.qdsd_signing_details qs
            JOIN public.qdsd_details qd
                ON qs.qdsd_id = qd.id
            LEFT JOIN public.qdsd_pairing p
                ON p.id = qs.pairing_id
            LEFT JOIN public.mobile_device_details md
                ON md.id = p.mobile_device_id
            LEFT JOIN public.subscriber_details sd
                ON sd.id = md.subscriber_id
            WHERE qs.status = 25
              AND NOT EXISTS (
                  SELECT 1
                  FROM public.qdsd_action_log al
                  JOIN public.master_qdsd_action mqa
                      ON mqa.id = al.action_id
                  WHERE al.qdsd_id = qs.qdsd_id
                    AND al.transaction_id IS NOT NULL
                    AND al.transaction_id = qs.transaction_id
                    AND mqa.action_name IN (
                        'Signing Approval Expired',
                        'Signing Request Expired'
                    )
              )
        ) usage
        ORDER BY usage.sort_date DESC
        """, nativeQuery = true)
    List<ReportRowProjection> findQdsdUsageReport();


    // Device Report — registered phones (live inventory).
    // QDSD id is the device currently linked from qdsd_details, else latest pairing.
    @Query(value = """
        SELECT
            md.id AS "recordId",
            qd.qdsd_id AS "qdsdId",
            md.device_id AS "deviceId",
            md.device_model AS "deviceModel",
            sd.name AS "subscriberName",
            sd.organization_name AS "organization",
            TO_CHAR(
                md.created_date AT TIME ZONE 'Asia/Kolkata',
                'DD Mon YYYY, HH12:MI AM'
            ) AS "eventDate",
            CASE md.status
                WHEN 1 THEN 'Active'
                WHEN 0 THEN 'Revoked'
                ELSE CAST(md.status AS varchar)
            END AS "status",
            NULL::varchar AS "actionName",
            NULL::varchar AS "serialNumber",
            NULL::varchar AS "certificateType",
            NULL::varchar AS "transactionId",
            NULL::varchar AS "documentName",
            NULL::varchar AS "signingPlatform",
            NULL::varchar AS "signedDate",
            NULL::varchar AS "failureReason"
        FROM public.mobile_device_details md
        LEFT JOIN public.subscriber_details sd
            ON md.subscriber_id = sd.id
        LEFT JOIN LATERAL (
            SELECT x.qdsd_id
            FROM (
                SELECT
                    q.qdsd_id,
                    0 AS priority,
                    COALESCE(q.updated_date, q.created_date) AS sort_ts
                FROM public.qdsd_details q
                WHERE q.mobile_device_id = md.id

                UNION ALL

                SELECT
                    q.qdsd_id,
                    1 AS priority,
                    p.created_date AS sort_ts
                FROM public.qdsd_pairing p
                JOIN public.qdsd_details q
                    ON q.id = p.qdsd_id
                WHERE p.mobile_device_id = md.id
            ) x
            ORDER BY x.priority ASC, x.sort_ts DESC NULLS LAST
            LIMIT 1
        ) qd ON TRUE
        ORDER BY md.created_date DESC
        """, nativeQuery = true)
    List<ReportRowProjection> findDeviceReport();


    // Failure Report — every Activity History failure already stored in the DB.
    // Action-log failures use the same action names as QDSD error history.
    // Signing declined/failed/expired rows with no matching action log are added
    // so History signing records are not dropped. Read-only; no schema change.
    @Query(value = """
        SELECT
            al.id AS "recordId",
            qd.qdsd_id AS "qdsdId",
            md.device_id AS "deviceId",
            md.device_model AS "deviceModel",
            """
            + PairingActivityLabel.REPORT
            + """
             AS "actionName",
            TO_CHAR(
                al.created_date AT TIME ZONE 'Asia/Kolkata',
                'DD Mon YYYY, HH12:MI AM'
            ) AS "eventDate",
            """
            + PairingActivityLabel.REPORT
            + """
             AS "status",
            qs.requester_name AS "subscriberName",
            COALESCE(NULLIF(BTRIM(qs.organization), ''), sd.organization_name) AS "organization",
            NULL::varchar AS "serialNumber",
            NULL::varchar AS "certificateType",
            al.transaction_id AS "transactionId",
            qs.doc_name AS "documentName",
            qs.signing_platform AS "signingPlatform",
            NULL::varchar AS "signedDate",
            COALESCE(
                CASE
                    WHEN mqa.action_name IN (
                        'Signing Declined',
                        'Signing Failed',
                        'Signing Approval Expired',
                        'Signing Request Expired'
                    ) THEN COALESCE(
                        NULLIF(BTRIM(qs.failure_reason), ''),
                        NULLIF(BTRIM(qs.approval_remarks), '')
                    )
                END,
                CASE
                    WHEN mqa.action_name = 'DSC Download Failed' THEN dsc.failure_reason
                END,
                NULLIF(BTRIM(al.host_details), ''),
                NULLIF(BTRIM(qs.doc_name), ''),
                """
                + PairingActivityLabel.REPORT
                + """
            ) AS "failureReason",
            al.created_date AS sort_date
        FROM public.qdsd_action_log al
        JOIN public.master_qdsd_action mqa
            ON al.action_id = mqa.id
        LEFT JOIN public.qdsd_details qd
            ON al.qdsd_id = qd.id
        LEFT JOIN public.qdsd_pairing p
            ON p.id = al.pairing_id
        LEFT JOIN public.mobile_device_details md
            ON md.id = COALESCE(al.mobile_device_id, p.mobile_device_id)
        LEFT JOIN public.subscriber_details sd
            ON sd.id = md.subscriber_id
        LEFT JOIN LATERAL (
            SELECT
                signing.failure_reason,
                signing.approval_remarks,
                signing.doc_name,
                signing.organization,
                signing.requester_name,
                signing.signing_platform
            FROM public.qdsd_signing_details signing
            WHERE signing.qdsd_id = al.qdsd_id
              AND al.transaction_id IS NOT NULL
              AND signing.transaction_id = al.transaction_id
            ORDER BY signing.created_date DESC, signing.id DESC
            LIMIT 1
        ) qs ON mqa.action_name IN (
            'Signing Declined',
            'Signing Failed',
            'Signing Approval Expired',
            'Signing Request Expired'
        )
        LEFT JOIN LATERAL (
            SELECT NULLIF(
                       (regexp_match(
                           convert_from(c.envelope, 'UTF8'),
                           '(^|\\n)failure_reason=([^\\n]*)'
                       ))[2],
                       ''
                   ) AS failure_reason
            FROM public.qdsd_command c
            WHERE c.qdsd_id = al.qdsd_id
              AND c.kind = 'DSC'
              AND c.created_date <= al.created_date
              AND (
                  al.pairing_id IS NULL
                  OR c.pairing_id = al.pairing_id
                  OR c.pairing_id IS NULL
              )
            ORDER BY
                CASE
                    WHEN al.pairing_id IS NOT NULL
                         AND c.pairing_id = al.pairing_id THEN 0
                    WHEN c.pairing_id IS NULL THEN 1
                    ELSE 2
                END,
                c.created_date DESC,
                c.id DESC
            LIMIT 1
        ) dsc ON mqa.action_name = 'DSC Download Failed'
        WHERE mqa.action_name IN (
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

        UNION ALL

        SELECT
            qs.id AS "recordId",
            qd.qdsd_id AS "qdsdId",
            md.device_id AS "deviceId",
            md.device_model AS "deviceModel",
            CASE qs.status
                WHEN 21 THEN 'Signing Declined'
                WHEN 24 THEN 'Signing Failed'
                WHEN 25 THEN 'Signing Approval Expired'
                ELSE 'Signing failure'
            END AS "actionName",
            TO_CHAR(
                CASE
                    WHEN qs.status = 21 THEN COALESCE(qs.approval_date, qs.updated_date, qs.created_date)
                    WHEN qs.status = 25 THEN COALESCE(qs.updated_date, qs.expires_at, qs.created_date)
                    ELSE COALESCE(qs.updated_date, qs.created_date)
                END AT TIME ZONE 'Asia/Kolkata',
                'DD Mon YYYY, HH12:MI AM'
            ) AS "eventDate",
            CASE qs.status
                WHEN 21 THEN 'Signing Declined'
                WHEN 24 THEN 'Signing Failed'
                WHEN 25 THEN 'Signing Approval Expired'
                ELSE 'Signing failure'
            END AS "status",
            qs.requester_name AS "subscriberName",
            COALESCE(NULLIF(BTRIM(qs.organization), ''), sd.organization_name) AS "organization",
            NULL::varchar AS "serialNumber",
            NULL::varchar AS "certificateType",
            qs.transaction_id AS "transactionId",
            qs.doc_name AS "documentName",
            qs.signing_platform AS "signingPlatform",
            NULL::varchar AS "signedDate",
            COALESCE(
                NULLIF(BTRIM(qs.failure_reason), ''),
                NULLIF(BTRIM(qs.approval_remarks), ''),
                NULLIF(BTRIM(qs.doc_name), ''),
                CASE qs.status
                    WHEN 21 THEN 'Signing Declined'
                    WHEN 24 THEN 'Signing Failed'
                    WHEN 25 THEN 'Signing Approval Expired'
                    ELSE 'Signing failure'
                END
            ) AS "failureReason",
            CASE
                WHEN qs.status = 21 THEN COALESCE(qs.approval_date, qs.updated_date, qs.created_date)
                WHEN qs.status = 25 THEN COALESCE(qs.updated_date, qs.expires_at, qs.created_date)
                ELSE COALESCE(qs.updated_date, qs.created_date)
            END AS sort_date
        FROM public.qdsd_signing_details qs
        JOIN public.qdsd_details qd
            ON qs.qdsd_id = qd.id
        LEFT JOIN public.qdsd_pairing p
            ON p.id = qs.pairing_id
        LEFT JOIN public.mobile_device_details md
            ON md.id = p.mobile_device_id
        LEFT JOIN public.subscriber_details sd
            ON sd.id = md.subscriber_id
        WHERE qs.status IN (21, 24, 25)
          AND NOT EXISTS (
              SELECT 1
              FROM public.qdsd_action_log al
              JOIN public.master_qdsd_action mqa
                  ON mqa.id = al.action_id
              WHERE al.qdsd_id = qs.qdsd_id
                AND al.transaction_id IS NOT NULL
                AND al.transaction_id = qs.transaction_id
                AND (
                    (qs.status = 21 AND mqa.action_name = 'Signing Declined')
                    OR (qs.status = 24 AND mqa.action_name = 'Signing Failed')
                    OR (qs.status = 25 AND mqa.action_name IN (
                        'Signing Approval Expired',
                        'Signing Request Expired'
                    ))
                )
          )
        ORDER BY sort_date DESC
        """, nativeQuery = true)
    List<ReportRowProjection> findFailureReport();


    // DSC Download Report — successful certs + failed download actions.
    // Device ID only from the event's pairing/mobile (never current QDSD phone).
    @Query(value = """
        WITH downloaded_certificates AS (
            SELECT
                cert.id,
                cert.qdsd_id,
                cert.pairing_id,
                cert.serial_number,
                cert.certificate_type,
                cert.downloaded_date
            FROM public.qdsd_downloaded_certificates cert
            WHERE cert.status = 1
        ),

        failed_downloads AS (
            SELECT
                al.id AS action_record_id,
                al.qdsd_id,
                al.pairing_id,
                al.mobile_device_id,
                al.created_date
            FROM public.qdsd_action_log al
            JOIN public.master_qdsd_action mqa
                ON al.action_id = mqa.id
            WHERE mqa.action_name = 'DSC Download Failed'
        )

        SELECT
            cert.id AS "recordId",
            qd.qdsd_id AS "qdsdId",
            md.device_id AS "deviceId",
            md.device_model AS "deviceModel",
            cert.serial_number AS "serialNumber",
            cert.certificate_type AS "certificateType",
            'Downloaded'::varchar AS "status",
            TO_CHAR(
                cert.downloaded_date AT TIME ZONE 'Asia/Kolkata',
                'DD Mon YYYY, HH12:MI AM'
            ) AS "eventDate",
            NULL::varchar AS "subscriberName",
            NULL::varchar AS "organization",
            NULL::varchar AS "actionName",
            NULL::varchar AS "transactionId",
            NULL::varchar AS "documentName",
            NULL::varchar AS "signingPlatform",
            NULL::varchar AS "signedDate",
            NULL::varchar AS "failureReason",
            cert.downloaded_date AS sort_date
        FROM downloaded_certificates cert
        JOIN public.qdsd_details qd
            ON cert.qdsd_id = qd.id
        LEFT JOIN public.qdsd_pairing p
            ON p.id = cert.pairing_id
        LEFT JOIN public.mobile_device_details md
            ON md.id = p.mobile_device_id

        UNION ALL

        SELECT
            fd.action_record_id AS "recordId",
            qd.qdsd_id AS "qdsdId",
            md.device_id AS "deviceId",
            md.device_model AS "deviceModel",
            NULL::varchar AS "serialNumber",
            NULL::varchar AS "certificateType",
            'Download Failed'::varchar AS "status",
            TO_CHAR(
                fd.created_date AT TIME ZONE 'Asia/Kolkata',
                'DD Mon YYYY, HH12:MI AM'
            ) AS "eventDate",
            NULL::varchar AS "subscriberName",
            NULL::varchar AS "organization",
            'DSC Download Failed'::varchar AS "actionName",
            NULL::varchar AS "transactionId",
            NULL::varchar AS "documentName",
            NULL::varchar AS "signingPlatform",
            NULL::varchar AS "signedDate",
            dsc.failure_reason AS "failureReason",
            fd.created_date AS sort_date
        FROM failed_downloads fd
        JOIN public.qdsd_details qd
            ON fd.qdsd_id = qd.id
        LEFT JOIN public.qdsd_pairing p
            ON p.id = fd.pairing_id
        LEFT JOIN public.mobile_device_details md
            ON md.id = COALESCE(fd.mobile_device_id, p.mobile_device_id)
        LEFT JOIN LATERAL (
            SELECT NULLIF(
                       (regexp_match(
                           convert_from(c.envelope, 'UTF8'),
                           '(^|\\n)failure_reason=([^\\n]*)'
                       ))[2],
                       ''
                   ) AS failure_reason
            FROM public.qdsd_command c
            WHERE c.qdsd_id = fd.qdsd_id
              AND c.kind = 'DSC'
              AND c.created_date <= fd.created_date
              AND (
                  fd.pairing_id IS NULL
                  OR c.pairing_id = fd.pairing_id
                  OR c.pairing_id IS NULL
              )
            ORDER BY
                CASE
                    WHEN fd.pairing_id IS NOT NULL
                         AND c.pairing_id = fd.pairing_id THEN 0
                    WHEN c.pairing_id IS NULL THEN 1
                    ELSE 2
                END,
                c.created_date DESC,
                c.id DESC
            LIMIT 1
        ) dsc ON TRUE

        ORDER BY sort_date DESC NULLS LAST
        """, nativeQuery = true)
    List<ReportRowProjection> findDscDownloadReport();


    // Signing Report — all signing attempts.
    // Device ID only from qs.pairing_id → pairing mobile (never current QDSD phone).
    // Blank Device ID is correct when pairing_id was not stored on the signing row.
    @Query(value = """
        SELECT
            qs.id AS "recordId",
            qd.qdsd_id AS "qdsdId",
            md.device_id AS "deviceId",
            md.device_model AS "deviceModel",
            qs.transaction_id AS "transactionId",
            qs.doc_name AS "documentName",
            qs.signing_platform AS "signingPlatform",
            CAST(qs.status AS varchar) AS "status",
            TO_CHAR(
                qs.signed_date AT TIME ZONE 'Asia/Kolkata',
                'DD Mon YYYY, HH12:MI AM'
            ) AS "signedDate",
            TO_CHAR(
                COALESCE(
                    qs.signed_date,
                    qs.approval_date,
                    qs.updated_date,
                    qs.created_date
                ) AT TIME ZONE 'Asia/Kolkata',
                'DD Mon YYYY, HH12:MI AM'
            ) AS "eventDate",
            qs.requester_name AS "subscriberName",
            qs.organization AS "organization",
            qs.failure_reason AS "failureReason",
            NULL::varchar AS "actionName",
            NULL::varchar AS "serialNumber",
            NULL::varchar AS "certificateType"
        FROM public.qdsd_signing_details qs
        JOIN public.qdsd_details qd
            ON qs.qdsd_id = qd.id
        LEFT JOIN public.qdsd_pairing p
            ON p.id = qs.pairing_id
        LEFT JOIN public.mobile_device_details md
            ON md.id = p.mobile_device_id
        ORDER BY COALESCE(
            qs.signed_date,
            qs.approval_date,
            qs.updated_date,
            qs.created_date
        ) DESC
        """, nativeQuery = true)
    List<ReportRowProjection> findSigningReport();

}
