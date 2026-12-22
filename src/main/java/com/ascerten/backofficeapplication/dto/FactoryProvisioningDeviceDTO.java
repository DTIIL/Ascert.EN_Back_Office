package com.ascerten.backofficeapplication.dto;

import java.time.OffsetDateTime;

public record FactoryProvisioningDeviceDTO(
        String deviceId,
        String secureElementId,
        String factoryId,
        String status,
        String publicKey,
        String vendorAttestation,
        String qcData,
        Integer firmwareVersion,
        OffsetDateTime createdAt,
        OffsetDateTime updatedAt,
        String lifecycle,
        Integer bindingNo,
        Integer keygenCounter,
        Integer signCounter,
        String serialNumber,
        String publicKeyLabel,
        String failureOutcome,
        String failureReason,
        Boolean attestVerified,
        String deviceCertHash
) {
}
