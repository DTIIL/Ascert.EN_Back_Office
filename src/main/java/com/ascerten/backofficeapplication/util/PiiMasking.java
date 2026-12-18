package com.ascerten.backofficeapplication.util;

/**
 * Display masking for Back Office PII.
 * Masks email, mobile, and subscriber / requester names only.
 * Does not mask Back Office user names, organization, serial numbers, or device identifiers.
 */
public final class PiiMasking {

    private PiiMasking() {
    }

    public static String email(String email) {
        if (email == null || email.isBlank()) {
            return email;
        }
        String trimmed = email.trim();
        int at = trimmed.indexOf('@');
        if (at <= 0 || at == trimmed.length() - 1) {
            return maskTail(trimmed, 2);
        }
        String local = trimmed.substring(0, at);
        String domain = trimmed.substring(at);
        if (local.length() <= 2) {
            return local.charAt(0) + "***" + domain;
        }
        return local.substring(0, 2) + "***" + domain;
    }

    public static String mobile(String mobile) {
        if (mobile == null || mobile.isBlank()) {
            return mobile;
        }
        String digits = mobile.replaceAll("\\D", "");
        if (digits.length() < 4) {
            return "••••";
        }
        String last4 = digits.substring(digits.length() - 4);
        if (digits.length() == 10) {
            return "••••••" + last4;
        }
        if (digits.length() == 12 && digits.startsWith("91")) {
            return "+91 ••••••" + last4;
        }
        return "••••" + last4;
    }

    public static String mobile(Long mobile) {
        if (mobile == null) {
            return null;
        }
        return mobile(String.valueOf(mobile));
    }

    /** Masks personal names (subscriber, requester, assigned user). */
    public static String name(String name) {
        if (name == null || name.isBlank()) {
            return name;
        }
        String trimmed = name.trim();
        if (trimmed.length() <= 2) {
            return trimmed.charAt(0) + "•";
        }
        return trimmed.charAt(0)
                + "•".repeat(Math.min(trimmed.length() - 2, 6))
                + trimmed.charAt(trimmed.length() - 1);
    }

    private static String maskTail(String value, int visibleTail) {
        if (value.length() <= visibleTail) {
            return "•".repeat(value.length());
        }
        return "•".repeat(value.length() - visibleTail)
                + value.substring(value.length() - visibleTail);
    }
}
