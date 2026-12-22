package com.ascerten.backofficeapplication.util;

/**
 * Engraved factory serials are {@code DT} + 3 batch digits + 2 vendor digits
 * + 5 running digits + one ISO/IEC 7064 MOD 11,10 check digit.
 */
public final class FactorySerials {

    public static final String PREFIX = "DT";
    public static final int SERIAL_LENGTH = 13;
    public static final int BODY_LENGTH = 10;

    private FactorySerials() {
    }

    public static char checkDigit(String tenDigits) {
        if (tenDigits == null || !tenDigits.matches("[0-9]{10}")) {
            throw new IllegalArgumentException("Checksum input must be 10 digits");
        }
        int product = 10;
        for (int i = 0; i < tenDigits.length(); i++) {
            int sum = (product + (tenDigits.charAt(i) - '0')) % 10;
            if (sum == 0) {
                sum = 10;
            }
            product = (2 * sum) % 11;
        }
        int check = (11 - product) % 10;
        return (char) ('0' + check);
    }

    public static String generate(String batchId, String vendorCode, int runningNumber) {
        String batch = pad(batchId, 3, "batch ID");
        String vendor = pad(vendorCode, 2, "vendor code");
        if (runningNumber < 1 || runningNumber > 99999) {
            throw new IllegalArgumentException("Running number must be between 00001 and 99999");
        }
        String running = String.format("%05d", runningNumber);
        String body = batch + vendor + running;
        return PREFIX + body + checkDigit(body);
    }

    public static boolean isValid(String serial, String batchId) {
        if (serial == null || serial.length() != SERIAL_LENGTH || !serial.matches("DT[0-9]{11}")) {
            return false;
        }
        char expected = checkDigit(serial.substring(2, 12));
        if (serial.charAt(12) != expected) {
            return false;
        }
        return batchId == null || batchId.equals(serial.substring(2, 5));
    }

    public static String batchId(String serial) {
        requireSerial(serial);
        return serial.substring(2, 5);
    }

    public static String vendorCode(String serial) {
        requireSerial(serial);
        return serial.substring(5, 7);
    }

    public static String runningNumber(String serial) {
        requireSerial(serial);
        return serial.substring(7, 12);
    }

    public static String checkDigitOf(String serial) {
        requireSerial(serial);
        return serial.substring(12, 13);
    }

    private static void requireSerial(String serial) {
        if (!isValid(serial, null)) {
            throw new IllegalArgumentException("Serial number is invalid");
        }
    }

    private static String pad(String value, int width, String field) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException("Invalid " + field);
        }
        String digits = value.trim();
        if (!digits.matches("[0-9]{1," + width + "}")) {
            throw new IllegalArgumentException("Invalid " + field);
        }
        String padded = "0".repeat(width - digits.length()) + digits;
        if (padded.length() != width) {
            throw new IllegalArgumentException("Invalid " + field);
        }
        return padded;
    }
}
