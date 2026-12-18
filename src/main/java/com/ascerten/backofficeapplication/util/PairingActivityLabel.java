package com.ascerten.backofficeapplication.util;

/**
 * Display labels for pairing / signing activity.
 * Middleware cancel was stored as Pairing Declined. Registration status 3 is a
 * middleware cancel. Status 5 is a subscriber decline and stays Pairing Declined.
 * QDSD Paired written when the approval request is sent has no bind history yet,
 * so that row is shown as Pairing Approval Requested.
 * Legacy master name "Signing Request Expired" is shown as
 * "Signing Approval Expired" to match "Signing Approval Requested".
 * Display only; the stored action is not changed.
 */
public final class PairingActivityLabel {

    private PairingActivityLabel() {
    }

    public static final String ACTION_LOG = """
            CASE
                WHEN a.action_name = 'Pairing Declined'
                 AND (
                    SELECT r.status
                    FROM qdsd_mobile_registration r
                    WHERE r.qdsd_id = l.qdsd_id
                      AND r.status IN (3, 5)
                      AND r.updated_date IS NOT NULL
                      AND ABS(EXTRACT(EPOCH FROM (r.updated_date - l.created_date))) <= 2
                      AND (
                          NULLIF(BTRIM(l.host_details), '') IS NULL
                          OR NULLIF(BTRIM(r.requested_hostname), '') IS NULL
                          OR BTRIM(r.requested_hostname) = BTRIM(l.host_details)
                      )
                    ORDER BY ABS(EXTRACT(EPOCH FROM (r.updated_date - l.created_date))), r.id DESC
                    LIMIT 1
                 ) = 3
                THEN 'Pairing Cancelled'
                WHEN a.action_name = 'QDSD Paired'
                 AND NOT EXISTS (
                    SELECT 1
                    FROM qdsd_mobile_history h
                    WHERE h.qdsd_id = l.qdsd_id
                      AND ABS(EXTRACT(EPOCH FROM (h.created_date - l.created_date))) <= 2
                 )
                THEN 'Pairing Approval Requested'
                WHEN a.action_name = 'Signing Request Expired'
                THEN 'Signing Approval Expired'
                ELSE a.action_name
            END
            """;

    public static final String REPORT = """
            CASE
                WHEN mqa.action_name = 'Pairing Declined'
                 AND (
                    SELECT r.status
                    FROM public.qdsd_mobile_registration r
                    WHERE r.qdsd_id = al.qdsd_id
                      AND r.status IN (3, 5)
                      AND r.updated_date IS NOT NULL
                      AND ABS(EXTRACT(EPOCH FROM (r.updated_date - al.created_date))) <= 2
                      AND (
                          NULLIF(BTRIM(al.host_details), '') IS NULL
                          OR NULLIF(BTRIM(r.requested_hostname), '') IS NULL
                          OR BTRIM(r.requested_hostname) = BTRIM(al.host_details)
                      )
                    ORDER BY ABS(EXTRACT(EPOCH FROM (r.updated_date - al.created_date))), r.id DESC
                    LIMIT 1
                 ) = 3
                THEN 'Pairing Cancelled'
                WHEN mqa.action_name = 'QDSD Paired'
                 AND NOT EXISTS (
                    SELECT 1
                    FROM public.qdsd_mobile_history h
                    WHERE h.qdsd_id = al.qdsd_id
                      AND ABS(EXTRACT(EPOCH FROM (h.created_date - al.created_date))) <= 2
                 )
                THEN 'Pairing Approval Requested'
                WHEN mqa.action_name = 'Signing Request Expired'
                THEN 'Signing Approval Expired'
                ELSE mqa.action_name
            END
            """;
}
