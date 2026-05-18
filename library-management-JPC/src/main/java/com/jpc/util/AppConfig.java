package com.jpc.util;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

public final class AppConfig {

    private static final Properties FILE_PROPERTIES = loadFileProperties();

    private AppConfig() {
    }

    public static String require(String propertyKey, String envKey) {
        String value = getOptional(propertyKey, envKey, null);
        if (isBlank(value)) {
            throw new IllegalStateException("Missing required configuration: " + propertyKey + " / " + envKey);
        }
        return value;
    }

    public static String getOptional(String propertyKey, String envKey, String defaultValue) {
        String value = System.getProperty(propertyKey);

        if (isBlank(value)) {
            value = System.getenv(envKey);
        }

        if (isBlank(value)) {
            value = FILE_PROPERTIES.getProperty(propertyKey);
        }

        return isBlank(value) ? defaultValue : value;
    }

    public static boolean getBoolean(String propertyKey, String envKey, boolean defaultValue) {
        String value = getOptional(propertyKey, envKey, Boolean.toString(defaultValue));
        return Boolean.parseBoolean(value.trim());
    }

    public static int getInt(String propertyKey, String envKey, int defaultValue) {
        String value = getOptional(propertyKey, envKey, Integer.toString(defaultValue));
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException exception) {
            throw new IllegalStateException("Invalid integer configuration: " + propertyKey + " / " + envKey, exception);
        }
    }

    private static Properties loadFileProperties() {
        Properties properties = new Properties();

        try (InputStream inputStream = AppConfig.class.getClassLoader().getResourceAsStream("application.properties")) {
            if (inputStream != null) {
                properties.load(inputStream);
            }
        } catch (IOException exception) {
            throw new IllegalStateException("Failed to load application.properties", exception);
        }

        return properties;
    }

    private static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
