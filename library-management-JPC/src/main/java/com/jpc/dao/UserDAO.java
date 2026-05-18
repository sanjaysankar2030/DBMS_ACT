package com.jpc.dao;

import com.jpc.model.User;
import com.jpc.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class UserDAO {

    private static final String INSERT_USER = "INSERT INTO users (" +
            "full_name, email, password_hash, verified, email_verification_token, " +
            "email_verification_expires_at, email_verified_at, last_login_at, active" +
            ") VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String SELECT_COLS =
            "id, full_name, email, password_hash, verified, " +
            "email_verification_token, email_verification_expires_at, email_verified_at, " +
            "last_login_at, active, role, created_at, updated_at";

    private static final String SELECT_USER_BY_ID =
            "SELECT " + SELECT_COLS + " FROM users WHERE id = ?";

    private static final String SELECT_USER_BY_EMAIL =
            "SELECT " + SELECT_COLS + " FROM users WHERE email = ?";

    private static final String SELECT_VERIFIED_ACTIVE_USER_BY_EMAIL =
            "SELECT " + SELECT_COLS + " FROM users WHERE email = ? AND verified = 1 AND active = 1";

    private static final String SELECT_ALL_USERS =
            "SELECT " + SELECT_COLS + " FROM users ORDER BY created_at DESC";

    private static final String SET_USER_ROLE =
            "UPDATE users SET role = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?";

    private static final String SET_USER_ACTIVE =
            "UPDATE users SET active = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?";

    private static final String VERIFY_USER = "UPDATE users SET verified = 1, email_verified_at = CURRENT_TIMESTAMP, " +
            "email_verification_token = NULL, email_verification_expires_at = NULL, updated_at = CURRENT_TIMESTAMP " +
            "WHERE email_verification_token = ? AND verified = 0 AND active = 1 " +
            "AND email_verification_expires_at IS NOT NULL AND email_verification_expires_at >= CURRENT_TIMESTAMP";

    private static final String SAVE_OTP =
            "UPDATE users SET otp_code = ?, otp_expires_at = ?, updated_at = CURRENT_TIMESTAMP " +
            "WHERE email = ? AND active = 1";

    private static final String VERIFY_OTP =
            "UPDATE users SET verified = 1, email_verified_at = CURRENT_TIMESTAMP, " +
            "otp_code = NULL, otp_expires_at = NULL, updated_at = CURRENT_TIMESTAMP " +
            "WHERE email = ? AND otp_code = ? AND otp_expires_at IS NOT NULL " +
            "AND otp_expires_at >= CURRENT_TIMESTAMP AND verified = 0 AND active = 1";

    private static final String UPDATE_LAST_LOGIN = "UPDATE users SET last_login_at = CURRENT_TIMESTAMP, " +
            "updated_at = CURRENT_TIMESTAMP WHERE id = ?";

    private static final String UPDATE_PASSWORD_HASH = "UPDATE users SET password_hash = ?, " +
            "updated_at = CURRENT_TIMESTAMP WHERE id = ?";

    private static final String DELETE_USER = "DELETE FROM users WHERE id = ?";

    /**
     * Permanently deletes a user by id. Used only to roll back an orphaned
     * registration when email delivery fails before the user has verified.
     */
    public boolean deleteUser(long userId) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(DELETE_USER)) {
            statement.setLong(1, userId);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to delete user.", exception);
        }
    }

    public User createUser(User user) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(INSERT_USER, Statement.RETURN_GENERATED_KEYS)) {
            bindCreateUser(statement, user);
            int affectedRows = statement.executeUpdate();
            if (affectedRows == 0) {
                throw new DAOException("Failed to create user: no rows inserted.");
            }

            try (ResultSet generatedKeys = statement.getGeneratedKeys()) {
                if (!generatedKeys.next()) {
                    throw new DAOException("Failed to create user: no generated key returned.");
                }
                long userId = generatedKeys.getLong(1);
                return findById(userId)
                        .orElseThrow(() -> new DAOException("Failed to load newly created user with id " + userId));
            }
        } catch (SQLException exception) {
            throw new DAOException("Failed to create user.", exception);
        }
    }

    public Optional<User> findByEmail(String email) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(SELECT_USER_BY_EMAIL)) {
            statement.setString(1, email);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapUser(resultSet));
                }
                return Optional.empty();
            }
        } catch (SQLException exception) {
            throw new DAOException("Failed to find user by email.", exception);
        }
    }

    public boolean verifyUser(String token) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(VERIFY_USER)) {
            statement.setString(1, token);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to verify user.", exception);
        }
    }

    /**
     * Stores (or replaces) the OTP and its expiry for the given email address.
     * Returns {@code true} if a matching active user row was found and updated.
     */
    public boolean saveOtp(String email, String otp, LocalDateTime expiresAt) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(SAVE_OTP)) {
            statement.setString(1, otp);
            setTimestamp(statement, 2, expiresAt);
            statement.setString(3, email);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to save OTP.", exception);
        }
    }

    /**
     * Validates the OTP and, if correct and unexpired, marks the user as verified
     * while clearing the OTP fields atomically in a single UPDATE.
     * Returns {@code true} when the user has been successfully verified.
     */
    public boolean verifyOtp(String email, String otp) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(VERIFY_OTP)) {
            statement.setString(1, email);
            statement.setString(2, otp);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to verify OTP.", exception);
        }
    }

    public Optional<User> findVerifiedActiveUserByEmail(String email) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(SELECT_VERIFIED_ACTIVE_USER_BY_EMAIL)) {
            statement.setString(1, email);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapUser(resultSet));
                }
                return Optional.empty();
            }
        } catch (SQLException exception) {
            throw new DAOException("Failed to find verified active user by email.", exception);
        }
    }

    public boolean updateLastLogin(long userId) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(UPDATE_LAST_LOGIN)) {
            statement.setLong(1, userId);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to update last login.", exception);
        }
    }

    public boolean updatePasswordHash(long userId, String passwordHash) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(UPDATE_PASSWORD_HASH)) {
            statement.setString(1, passwordHash);
            statement.setLong(2, userId);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to update password hash.", exception);
        }
    }

    /** Admin: returns every user in the system ordered by registration date. */
    public List<User> findAllUsers() {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(SELECT_ALL_USERS);
             ResultSet resultSet = statement.executeQuery()) {
            List<User> users = new ArrayList<>();
            while (resultSet.next()) {
                users.add(mapUser(resultSet));
            }
            return users;
        } catch (SQLException exception) {
            throw new DAOException("Failed to find all users.", exception);
        }
    }

    /** Admin: change a user's role to 'ADMIN' or 'USER'. */
    public boolean setUserRole(long userId, String role) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(SET_USER_ROLE)) {
            statement.setString(1, role);
            statement.setLong(2, userId);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to set user role.", exception);
        }
    }

    /** Admin: enable or disable a user account. */
    public boolean setUserActive(long userId, boolean active) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(SET_USER_ACTIVE)) {
            statement.setBoolean(1, active);
            statement.setLong(2, userId);
            return statement.executeUpdate() > 0;
        } catch (SQLException exception) {
            throw new DAOException("Failed to set user active state.", exception);
        }
    }

    private Optional<User> findById(long userId) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(SELECT_USER_BY_ID)) {
            statement.setLong(1, userId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapUser(resultSet));
                }
                return Optional.empty();
            }
        } catch (SQLException exception) {
            throw new DAOException("Failed to find user by id.", exception);
        }
    }

    private void bindCreateUser(PreparedStatement statement, User user) throws SQLException {
        statement.setString(1, user.getFullName());
        statement.setString(2, user.getEmail());
        statement.setString(3, user.getPasswordHash());
        statement.setBoolean(4, user.isVerified());
        statement.setString(5, user.getEmailVerificationToken());
        setTimestamp(statement, 6, user.getEmailVerificationExpiresAt());
        setTimestamp(statement, 7, user.getEmailVerifiedAt());
        setTimestamp(statement, 8, user.getLastLoginAt());
        statement.setBoolean(9, user.isActive());
    }

    private User mapUser(ResultSet resultSet) throws SQLException {
        return new User(
                resultSet.getLong("id"),
                resultSet.getString("full_name"),
                resultSet.getString("email"),
                resultSet.getString("password_hash"),
                resultSet.getBoolean("verified"),
                resultSet.getString("email_verification_token"),
                toLocalDateTime(resultSet.getTimestamp("email_verification_expires_at")),
                toLocalDateTime(resultSet.getTimestamp("email_verified_at")),
                toLocalDateTime(resultSet.getTimestamp("last_login_at")),
                resultSet.getBoolean("active"),
                resultSet.getString("role"),
                toLocalDateTime(resultSet.getTimestamp("created_at")),
                toLocalDateTime(resultSet.getTimestamp("updated_at"))
        );
    }

    private void setTimestamp(PreparedStatement statement, int parameterIndex, LocalDateTime value) throws SQLException {
        if (value == null) {
            statement.setTimestamp(parameterIndex, null);
        } else {
            statement.setTimestamp(parameterIndex, Timestamp.valueOf(value));
        }
    }

    private LocalDateTime toLocalDateTime(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toLocalDateTime();
    }
}
