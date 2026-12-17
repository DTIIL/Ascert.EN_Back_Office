package com.ascerten.backofficeapplication.dto;

import com.ascerten.backofficeapplication.util.PiiMasking;

/**
 * Report row with subscriber / requester names and emails masked for display.
 * Organization names, serial numbers, and Back Office user names stay unmasked.
 */
public record MaskedReportRow(
        Long recordId,
        String qdsdId,
        String deviceId,
        String deviceModel,
        String subscriberName,
        String organization,
        String actionName,
        String eventDate,
        String status,
        String serialNumber,
        String certificateType,
        String transactionId,
        String documentName,
        String signingPlatform,
        String signedDate,
        String failureReason
) implements ReportRowProjection {

    public static MaskedReportRow from(ReportRowProjection row) {
        if (row == null) {
            return null;
        }
        return new MaskedReportRow(
                row.getRecordId(),
                row.getQdsdId(),
                row.getDeviceId(),
                row.getDeviceModel(),
                PiiMasking.name(row.getSubscriberName()),
                // Users report maps email into organization; device report keeps org name.
                // Mask only values that look like emails; leave org names as-is.
                maskOrganizationOrEmail(row.getOrganization()),
                row.getActionName(),
                row.getEventDate(),
                row.getStatus(),
                row.getSerialNumber(),
                row.getCertificateType(),
                row.getTransactionId(),
                row.getDocumentName(),
                row.getSigningPlatform(),
                row.getSignedDate(),
                row.getFailureReason()
        );
    }

    private static String maskOrganizationOrEmail(String value) {
        if (value != null && value.contains("@")) {
            return PiiMasking.email(value);
        }
        return value;
    }

    @Override
    public Long getRecordId() {
        return recordId;
    }

    @Override
    public String getQdsdId() {
        return qdsdId;
    }

    @Override
    public String getDeviceId() {
        return deviceId;
    }

    @Override
    public String getDeviceModel() {
        return deviceModel;
    }

    @Override
    public String getSubscriberName() {
        return subscriberName;
    }

    @Override
    public String getOrganization() {
        return organization;
    }

    @Override
    public String getActionName() {
        return actionName;
    }

    @Override
    public String getEventDate() {
        return eventDate;
    }

    @Override
    public String getStatus() {
        return status;
    }

    @Override
    public String getSerialNumber() {
        return serialNumber;
    }

    @Override
    public String getCertificateType() {
        return certificateType;
    }

    @Override
    public String getTransactionId() {
        return transactionId;
    }

    @Override
    public String getDocumentName() {
        return documentName;
    }

    @Override
    public String getSigningPlatform() {
        return signingPlatform;
    }

    @Override
    public String getSignedDate() {
        return signedDate;
    }

    @Override
    public String getFailureReason() {
        return failureReason;
    }
}
