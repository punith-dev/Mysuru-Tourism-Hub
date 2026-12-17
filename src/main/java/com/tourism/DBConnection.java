package com.tourism;

import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Handles loading database and admin credentials from environment variables
 * (for Railway cloud deployment) with fallback to db.properties (for local dev),
 * and establishing JDBC connections to MySQL.
 */
public class DBConnection {

    private static final String CONFIG_FILE = "db.properties";
    private static final String DEFAULT_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEFAULT_JDBC_PARAMS =
            "sslMode=PREFERRED&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata";

    private static final String PLACEHOLDER_DB_USER = "YOUR_MYSQL_USERNAME";
    private static final String PLACEHOLDER_DB_PASS = "YOUR_MYSQL_PASSWORD";
    private static final String PLACEHOLDER_ADMIN_USER = "YOUR_ADMIN_USERNAME";
    private static final String PLACEHOLDER_ADMIN_PASS = "YOUR_ADMIN_PASSWORD";

    /**
     * Loads local configuration from src/main/resources/db.properties if present.
     * Returns an empty Properties object when db.properties is omitted (e.g. cloud builds).
     */
    public static Properties loadConfig() throws SQLException {
        Properties props = new Properties();
        try (InputStream input = DBConnection.class.getClassLoader().getResourceAsStream(CONFIG_FILE)) {
            if (input != null) {
                props.load(input);
            }
        } catch (IOException e) {
            throw new SQLException("Unable to read " + CONFIG_FILE + ": " + e.getMessage(), e);
        }
        return props;
    }

    /**
     * Creates and returns a new JDBC Connection to MySQL.
     * Priority:
     *   1. Cloud environment variables (DB_URL / MYSQL_URL / DATABASE_URL / MYSQLHOST...)
     *   2. Local fallback via db.properties
     */
    public static Connection getConnection() throws SQLException {
        Properties props = loadConfig();

        String driver = firstNonBlank(
                getEnv("DB_DRIVER"),
                props.getProperty("db.driver")
        );
        if (driver == null) {
            driver = DEFAULT_DRIVER;
        }

        // Parse Railway MYSQL_URL or DATABASE_URL if provided (mysql://user:pass@host:port/db)
        String[] uriParts = parseMysqlUri(firstNonBlank(getEnv("MYSQL_URL"), getEnv("DATABASE_URL")));

        String url = resolveJdbcUrl(props, uriParts);
        String username = firstNonBlank(
                getEnv("DB_USERNAME"),
                getEnv("DB_USER"),
                getEnv("MYSQLUSER"),
                uriParts != null ? uriParts[1] : null,
                props.getProperty("db.username")
        );
        String password = firstNonEmpty(
                System.getenv("DB_PASSWORD"),
                System.getenv("MYSQLPASSWORD"),
                uriParts != null ? uriParts[2] : null,
                props.getProperty("db.password")
        );

        if (isBlank(url) || isBlank(username)
                || PLACEHOLDER_DB_USER.equals(username)
                || PLACEHOLDER_DB_PASS.equals(password)
                || password == null) {
            throw new SQLException(
                "Database credentials are not configured yet. On Railway, set your MySQL "
                + "environment variables (MYSQLHOST, MYSQLPORT, MYSQLDATABASE, MYSQLUSER, "
                + "MYSQLPASSWORD, or DB_URL/DB_USERNAME/DB_PASSWORD). For local development, "
                + "copy db.properties.example to src/main/resources/db.properties and add your "
                + "local MySQL credentials."
            );
        }

        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                "MySQL JDBC Driver (" + driver + ") was not found. "
                + "Verify mysql-connector-j is included in the WAR library.", e
            );
        }

        return DriverManager.getConnection(url, username, password);
    }

    /**
     * Reads admin username from ADMIN_USERNAME env var or db.properties fallback.
     */
    public static String getAdminUsername() throws SQLException {
        Properties props = loadConfig();
        String adminUser = firstNonBlank(
                getEnv("ADMIN_USERNAME"),
                props.getProperty("admin.username")
        );
        if (isBlank(adminUser) || PLACEHOLDER_ADMIN_USER.equals(adminUser)) {
            throw new SQLException(
                "Admin login credentials are not configured yet. Set ADMIN_USERNAME and "
                + "ADMIN_PASSWORD environment variables (or configure admin.username and "
                + "admin.password in src/main/resources/db.properties for local development)."
            );
        }
        return adminUser;
    }

    /**
     * Reads admin password from ADMIN_PASSWORD env var or db.properties fallback.
     */
    public static String getAdminPassword() throws SQLException {
        Properties props = loadConfig();
        String adminPass = firstNonEmpty(
                System.getenv("ADMIN_PASSWORD"),
                props.getProperty("admin.password")
        );
        if (adminPass == null || adminPass.isEmpty() || PLACEHOLDER_ADMIN_PASS.equals(adminPass)) {
            throw new SQLException(
                "Admin login credentials are not configured yet. Set ADMIN_USERNAME and "
                + "ADMIN_PASSWORD environment variables (or configure admin.username and "
                + "admin.password in src/main/resources/db.properties for local development)."
            );
        }
        return adminPass;
    }

    /**
     * Converts JDBC exceptions into clear, helpful messages for the UI
     * without exposing sensitive configuration details.
     */
    public static String getFriendlyErrorMessage(Exception e) {
        if (e == null || e.getMessage() == null) {
            return "Unable to connect to the MySQL database. Please check your configuration.";
        }
        String msg = e.getMessage();
        String lower = msg.toLowerCase();

        if (lower.contains("not configured yet")) {
            return msg;
        }
        if (lower.contains("access denied")) {
            return "MySQL rejected the configured username or password. "
                 + "Please verify your environment variables (or db.properties locally).";
        }
        if (lower.contains("unknown database")) {
            return "The target MySQL database was not found. "
                 + "Please run database.sql and check your DB_NAME / MYSQLDATABASE setting.";
        }
        if (lower.contains("communications link failure") || lower.contains("connection refused")) {
            return "Cannot reach the MySQL server. Verify that MySQL is running and "
                 + "check your host/port environment variables (or local db.properties).";
        }
        return "Database connection error. Please check server logs and database settings.";
    }

    private static String resolveJdbcUrl(Properties props, String[] uriParts) {
        String explicitUrl = getEnv("DB_URL");
        if (explicitUrl != null) {
            return appendDefaultParamsIfMissing(explicitUrl);
        }

        if (uriParts != null && uriParts[0] != null) {
            return uriParts[0];
        }

        String host = firstNonBlank(getEnv("DB_HOST"), getEnv("MYSQLHOST"));
        if (host != null) {
            String port = firstNonBlank(getEnv("DB_PORT"), getEnv("MYSQLPORT"), "3306");
            String dbName = firstNonBlank(getEnv("DB_NAME"), getEnv("MYSQLDATABASE"), "mysuru_tourism");
            return "jdbc:mysql://" + host + ":" + port + "/" + dbName + "?" + DEFAULT_JDBC_PARAMS;
        }

        String localUrl = props.getProperty("db.url");
        if (localUrl != null && !localUrl.trim().isEmpty()) {
            return appendDefaultParamsIfMissing(localUrl.trim());
        }
        return null;
    }

    private static String appendDefaultParamsIfMissing(String jdbcUrl) {
        if (jdbcUrl.contains("?")) {
            return jdbcUrl;
        }
        return jdbcUrl + "?" + DEFAULT_JDBC_PARAMS;
    }

    /**
     * Parses mysql://user:password@host:port/database into [jdbcUrl, user, password].
     */
    private static String[] parseMysqlUri(String rawUri) {
        if (isBlank(rawUri)) {
            return null;
        }
        if (rawUri.startsWith("jdbc:mysql://")) {
            return new String[]{ appendDefaultParamsIfMissing(rawUri), null, null };
        }
        if (!rawUri.startsWith("mysql://")) {
            return null;
        }
        try {
            URI uri = URI.create(rawUri);
            String host = uri.getHost();
            if (isBlank(host)) {
                return null;
            }
            int port = uri.getPort() > 0 ? uri.getPort() : 3306;
            String path = uri.getPath();
            String dbName = (path != null && path.length() > 1) ? path.substring(1) : "mysuru_tourism";
            String query = uri.getRawQuery();
            String jdbcUrl = "jdbc:mysql://" + host + ":" + port + "/" + dbName
                    + "?" + (!isBlank(query) ? query : DEFAULT_JDBC_PARAMS);

            String user = null;
            String pass = null;
            String rawUserInfo = uri.getRawUserInfo();
            if (rawUserInfo != null) {
                int colonIndex = rawUserInfo.indexOf(':');
                if (colonIndex >= 0) {
                    user = URLDecoder.decode(rawUserInfo.substring(0, colonIndex), StandardCharsets.UTF_8);
                    pass = URLDecoder.decode(rawUserInfo.substring(colonIndex + 1), StandardCharsets.UTF_8);
                } else {
                    user = URLDecoder.decode(rawUserInfo, StandardCharsets.UTF_8);
                }
            }
            return new String[]{ jdbcUrl, user, pass };
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private static String getEnv(String key) {
        String value = System.getenv(key);
        return isBlank(value) ? null : value.trim();
    }

    private static String firstNonBlank(String... values) {
        for (String val : values) {
            if (!isBlank(val)) {
                return val.trim();
            }
        }
        return null;
    }

    private static String firstNonEmpty(String... values) {
        for (String val : values) {
            if (val != null && !val.isEmpty()) {
                return val;
            }
        }
        return null;
    }

    private static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
