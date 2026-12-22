package com.ascerten.backofficeapplication.dto;

/**
 * Live QDSD inventory row for the provisioning report.
 * Extra getters return null so shared report JSPs that touch
 * {@link ReportRowProjection}-style properties do not throw.
 */
public interface QdsdReportProjection {

    Long getQdsdRecordId();

    String getQdsdId();

    String getDeviceId();

    String getDeviceModel();

    String getLifecycle();

    String getQdsdStatus();

    String getLastUpdate();

    default String getActionName() {
        return null;
    }

    default String getEventDate() {
        return null;
    }

    default String getStatus() {
        return null;
    }

    default String getSubscriberName() {
        return null;
    }

    default String getOrganization() {
        return null;
    }

    default String getSerialNumber() {
        return null;
    }

    default String getCertificateType() {
        return null;
    }

    default String getTransactionId() {
        return null;
    }

    default String getDocumentName() {
        return null;
    }

    default String getSigningPlatform() {
        return null;
    }

    default String getSignedDate() {
        return null;
    }

    default String getFailureReason() {
        return null;
    }

    default String getSearchText() {
        return null;
    }

    default String getFactory() {
        return null;
    }
}
