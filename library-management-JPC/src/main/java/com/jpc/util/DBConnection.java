package com.jpc.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class DBConnection {

    private static final String DEFAULT_DRIVER = "com.mysql.cj.jdbc.Driver";

    private static final String DB_URL = AppConfig.require("db.url", "DB_URL");
    private static final String DB_USERNAME = AppConfig.require("db.username", "DB_USERNAME");
    private static final String DB_PASSWORD = AppConfig.require("db.password", "DB_PASSWORD");
    private static final String DB_DRIVER = AppConfig.getOptional("db.driver", "DB_DRIVER", DEFAULT_DRIVER);

    static {
        try {
            Class.forName(DB_DRIVER);
        } catch (ClassNotFoundException exception) {
            throw new IllegalStateException("Unable to load JDBC driver: " + DB_DRIVER, exception);
        }
    }

    private DBConnection() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD);
    }
}
