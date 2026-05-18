package com.jpc.util;

import java.security.SecureRandom;
import java.time.LocalDateTime;

public final class TokenUtil {

    private static final int TOKEN_BYTES = 32;
    private static final long DEFAULT_EXPIRY_HOURS = 24L;
    private static final int DEFAULT_OTP_EXPIRY_MINUTES = 10;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private TokenUtil() {
    }

    // ----------------------------------------------------------------
    // Link-based verification token (existing)
    // ----------------------------------------------------------------

    public static String generateVerificationToken() {
        byte[] bytes = new byte[TOKEN_BYTES];
        SECURE_RANDOM.nextBytes(bytes);
        StringBuilder builder = new StringBuilder(bytes.length * 2);
        for (byte current : bytes) {
            builder.append(String.format("%02x", current));
        }
        return builder.toString();
    }

    public static LocalDateTime generateExpiry() {
        return LocalDateTime.now().plusHours(resolveExpiryHours());
    }

    // ----------------------------------------------------------------
    // OTP (numeric code)
    // ----------------------------------------------------------------

    /**
     * Generates a zero-padded 6-digit OTP using a cryptographically secure
     * random source. The result is always exactly 6 characters.
     */
    public static String generateOtp() {
        int code = SECURE_RANDOM.nextInt(1_000_000); // 0 – 999 999
        return String.format("%06d", code);
    }

    /**
     * Returns the expiry timestamp for a newly generated OTP.
     * Duration is read from the system property {@code security.otp.expiry.minutes}
     * or the environment variable {@code OTP_EXPIRY_MINUTES}, defaulting to 10 minutes.
     */
    public static LocalDateTime generateOtpExpiry() {
        return LocalDateTime.now().plusMinutes(resolveOtpExpiryMinutes());
    }

    // ----------------------------------------------------------------
    // Private helpers
    // ----------------------------------------------------------------

    private static long resolveExpiryHours() {
        String configured = System.getProperty("security.verification.expiry.hours");
        if (configured == null || configured.isBlank()) {
            configured = System.getenv("VERIFICATION_EXPIRY_HOURS");
        }
        if (configured == null || configured.isBlank()) {
            return DEFAULT_EXPIRY_HOURS;
        }
        try {
            long hours = Long.parseLong(configured);
            if (hours <= 0) {
                throw new IllegalStateException("Verification expiry must be positive.");
            }
            return hours;
        } catch (NumberFormatException exception) {
            throw new IllegalStateException("Invalid verification expiry hours: " + configured, exception);
        }
    }

    private static long resolveOtpExpiryMinutes() {
        String configured = System.getProperty("security.otp.expiry.minutes");
        if (configured == null || configured.isBlank()) {
            configured = System.getenv("OTP_EXPIRY_MINUTES");
        }
        if (configured == null || configured.isBlank()) {
            return DEFAULT_OTP_EXPIRY_MINUTES;
        }
        try {
            long minutes = Long.parseLong(configured);
            if (minutes <= 0) {
                throw new IllegalStateException("OTP expiry must be positive.");
            }
            return minutes;
        } catch (NumberFormatException exception) {
            throw new IllegalStateException("Invalid OTP expiry minutes: " + configured, exception);
        }
    }
}

