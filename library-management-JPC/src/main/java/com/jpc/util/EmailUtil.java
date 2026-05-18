package com.jpc.util;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;

public final class EmailUtil {

    private static final Logger LOGGER = Logger.getLogger(EmailUtil.class.getName());
    private static final int DEFAULT_TIMEOUT_MILLIS = 15000;

    private EmailUtil() {
    }

    public static void sendEmail(String to, String subject, String body) {
        if (!AppConfig.getBoolean("mail.enabled", "MAIL_ENABLED", false)) {
            LOGGER.info("Email delivery is disabled. Verification email simulated to: " + to);
            LOGGER.info("Subject: " + subject);
            LOGGER.info("Body: " + body);
            return;
        }

        SmtpSettings settings = SmtpSettings.load();
        try {
            sendViaSmtp(settings, to, subject, body);
        } catch (IOException exception) {
            LOGGER.log(Level.SEVERE, "Failed to send verification email to " + to, exception);
            throw new IllegalStateException("Failed to send verification email.", exception);
        }
    }

    /**
     * Sends a 6-digit OTP to the given address.
     * Delegates to {@link #sendEmail} so all SMTP / logging behaviour is shared.
     */
    public static void sendOtpEmail(String to, String otp) {
        String subject = "Your JPC Library verification code";
        String body = "Hello,\n\n"
                + "Your one-time verification code for JPC Library is:\n\n"
                + "    " + otp + "\n\n"
                + "This code expires in 10 minutes.\n\n"
                + "If you did not request this code, you can safely ignore this email.\n\n"
                + "— JPC Library Team";
        sendEmail(to, subject, body);
    }

    private static void sendViaSmtp(SmtpSettings settings, String to, String subject, String body) throws IOException {
        Socket socket = new Socket();
        try {
            socket.connect(new InetSocketAddress(settings.host, settings.port), DEFAULT_TIMEOUT_MILLIS);
            socket.setSoTimeout(DEFAULT_TIMEOUT_MILLIS);

            SmtpSession session = new SmtpSession(socket);
            session.expect(220);
            session.ehlo(settings.ehloHost);

            if (settings.startTls) {
                session.command("STARTTLS", 220);
                socket = upgradeToTls(socket, settings.host, settings.port);
                session = new SmtpSession(socket);
                session.ehlo(settings.ehloHost);
            }

            session.authenticate(settings.username, settings.password);
            session.command("MAIL FROM:<" + sanitizeAddress(settings.from) + ">", 250);
            session.command("RCPT TO:<" + sanitizeAddress(to) + ">", 250, 251);
            session.command("DATA", 354);
            session.writeMessage(buildMessage(settings.from, to, subject, body));
            session.expect(250);
            session.command("QUIT", 221);
        } finally {
            socket.close();
        }
    }

    private static Socket upgradeToTls(Socket socket, String host, int port) throws IOException {
        SSLSocketFactory socketFactory = (SSLSocketFactory) SSLSocketFactory.getDefault();
        SSLSocket sslSocket = (SSLSocket) socketFactory.createSocket(socket, host, port, true);
        sslSocket.setSoTimeout(DEFAULT_TIMEOUT_MILLIS);
        sslSocket.startHandshake();
        return sslSocket;
    }

    private static String buildMessage(String from, String to, String subject, String body) {
        return "From: " + sanitizeHeader(from) + "\r\n"
                + "To: " + sanitizeHeader(to) + "\r\n"
                + "Subject: " + sanitizeHeader(subject) + "\r\n"
                + "MIME-Version: 1.0\r\n"
                + "Content-Type: text/plain; charset=UTF-8\r\n"
                + "\r\n"
                + body;
    }

    private static String sanitizeAddress(String address) {
        if (address == null || address.trim().isEmpty()) {
            throw new IllegalArgumentException("Email address is required.");
        }
        String sanitized = sanitizeHeader(address);
        if (!sanitized.contains("@")) {
            throw new IllegalArgumentException("Invalid email address: " + sanitized);
        }
        return sanitized;
    }

    private static String sanitizeHeader(String value) {
        return value == null ? "" : value.replace('\r', ' ').replace('\n', ' ').trim();
    }

    private static final class SmtpSettings {
        private final String host;
        private final int port;
        private final boolean startTls;
        private final String username;
        private final String password;
        private final String from;
        private final String ehloHost;

        private SmtpSettings(String host, int port, boolean startTls, String username, String password,
                String from, String ehloHost) {
            this.host = host;
            this.port = port;
            this.startTls = startTls;
            this.username = username;
            this.password = password;
            this.from = from;
            this.ehloHost = ehloHost;
        }

        private static SmtpSettings load() {
            String username = AppConfig.require("mail.username", "MAIL_USERNAME");
            return new SmtpSettings(
                    AppConfig.require("mail.host", "MAIL_HOST"),
                    AppConfig.getInt("mail.port", "MAIL_PORT", 587),
                    AppConfig.getBoolean("mail.starttls", "MAIL_STARTTLS", true),
                    username,
                    AppConfig.require("mail.password", "MAIL_PASSWORD"),
                    AppConfig.getOptional("mail.from", "MAIL_FROM", username),
                    AppConfig.getOptional("mail.ehloHost", "MAIL_EHLO_HOST", "localhost"));
        }
    }

    private static final class SmtpSession {
        private final BufferedReader reader;
        private final BufferedWriter writer;

        private SmtpSession(Socket socket) throws IOException {
            reader = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            writer = new BufferedWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8));
        }

        private void ehlo(String ehloHost) throws IOException {
            command("EHLO " + ehloHost, 250);
        }

        private void authenticate(String username, String password) throws IOException {
            command("AUTH LOGIN", 334);
            command(Base64.getEncoder().encodeToString(username.getBytes(StandardCharsets.UTF_8)), 334);
            command(Base64.getEncoder().encodeToString(password.getBytes(StandardCharsets.UTF_8)), 235);
        }

        private void command(String command, int... expectedCodes) throws IOException {
            writer.write(command);
            writer.write("\r\n");
            writer.flush();
            expect(expectedCodes);
        }

        private void writeMessage(String message) throws IOException {
            String[] lines = message.split("\\r?\\n", -1);
            for (String line : lines) {
                if (line.startsWith(".")) {
                    writer.write(".");
                }
                writer.write(line);
                writer.write("\r\n");
            }
            writer.write(".\r\n");
            writer.flush();
        }

        private void expect(int... expectedCodes) throws IOException {
            SmtpResponse response = readResponse();
            for (int expectedCode : expectedCodes) {
                if (response.code == expectedCode) {
                    return;
                }
            }
            throw new IOException("Unexpected SMTP response " + response.code + ": " + response.text);
        }

        private SmtpResponse readResponse() throws IOException {
            List<String> lines = new ArrayList<>();
            String line = reader.readLine();
            if (line == null) {
                throw new IOException("SMTP server closed the connection.");
            }
            lines.add(line);

            int code = parseCode(line);
            while (line.length() > 3 && line.charAt(3) == '-') {
                line = reader.readLine();
                if (line == null) {
                    throw new IOException("SMTP server closed the connection.");
                }
                lines.add(line);
                if (line.startsWith(Integer.toString(code) + " ")) {
                    break;
                }
            }

            return new SmtpResponse(code, String.join(" | ", lines));
        }

        private int parseCode(String line) throws IOException {
            if (line.length() < 3) {
                throw new IOException("Invalid SMTP response: " + line);
            }
            try {
                return Integer.parseInt(line.substring(0, 3));
            } catch (NumberFormatException exception) {
                throw new IOException("Invalid SMTP response: " + line, exception);
            }
        }
    }

    private static final class SmtpResponse {
        private final int code;
        private final String text;

        private SmtpResponse(int code, String text) {
            this.code = code;
            this.text = text;
        }
    }
}
