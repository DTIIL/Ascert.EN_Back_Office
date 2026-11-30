package com.ascerten.backofficeapplication.dto;

public record ClientDevice(
        String userAgent,
        String browserName,
        String browserVersion,
        String osName,
        String osVersion,
        String deviceType
) {

    public static ClientDevice unknown(String userAgent) {
        return new ClientDevice(
                userAgent,
                "Unknown",
                "Unknown",
                "Unknown",
                "Unknown",
                "Unknown"
        );
    }
}
