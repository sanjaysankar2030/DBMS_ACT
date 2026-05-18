package com.jpc.servlet;

import com.jpc.dao.DAOException;
import com.jpc.dao.UserDAO;
import com.jpc.util.EmailUtil;
import com.jpc.util.TokenUtil;
import com.jpc.util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Handles OTP-based email verification.
 *
 * <p>GET  /verify-otp?email=...            – shows the code-entry form
 * <p>POST /verify-otp  (action=verify)     – validates the submitted OTP
 * <p>POST /verify-otp  (action=resend)     – regenerates and re-emails the OTP
 */
@WebServlet("/verify-otp")
public class VerifyOtpServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(VerifyOtpServlet.class.getName());
    private static final String OTP_VIEW = "/verify-otp.jsp";

    private final UserDAO userDAO = new UserDAO();

    // ----------------------------------------------------------------
    // GET – render the OTP entry page
    // ----------------------------------------------------------------

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = resolveEmail(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Check if already verified (e.g. user navigated back)
        request.setAttribute("email", email);

        // Surface a "resent" confirmation if the user just requested a new code
        if ("true".equals(request.getParameter("resent"))) {
            request.setAttribute("infoMessage", "A new verification code has been sent to " + email + ".");
        }

        request.getRequestDispatcher(OTP_VIEW).forward(request, response);
    }

    // ----------------------------------------------------------------
    // POST – verify or resend
    // ----------------------------------------------------------------

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if ("resend".equals(action)) {
            handleResend(request, response);
        } else {
            handleVerify(request, response);
        }
    }

    // ----------------------------------------------------------------
    // Private – verify the submitted OTP
    // ----------------------------------------------------------------

    private void handleVerify(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = resolveEmail(request);
        String otp   = ValidationUtil.normalize(request.getParameter("otp"));

        // Basic shape check – must be exactly 6 digits
        if (email == null || otp == null || !otp.matches("\\d{6}")) {
            request.setAttribute("email", email != null ? email : "");
            request.setAttribute("errorMessage", "Please enter a valid 6-digit code.");
            request.getRequestDispatcher(OTP_VIEW).forward(request, response);
            return;
        }

        try {
            boolean verified = userDAO.verifyOtp(email, otp);
            if (verified) {
                response.sendRedirect(request.getContextPath() + "/login?verified=success");
            } else {
                request.setAttribute("email", email);
                request.setAttribute("errorMessage",
                        "The code is incorrect or has expired. Please try again or request a new code.");
                request.getRequestDispatcher(OTP_VIEW).forward(request, response);
            }
        } catch (DAOException exception) {
            throw new ServletException("Unable to verify OTP.", exception);
        }
    }

    // ----------------------------------------------------------------
    // Private – regenerate and resend the OTP
    // ----------------------------------------------------------------

    private void handleResend(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = resolveEmail(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            String newOtp    = TokenUtil.generateOtp();
            LocalDateTime expiry = TokenUtil.generateOtpExpiry();
            boolean saved    = userDAO.saveOtp(email, newOtp, expiry);

            if (saved) {
                EmailUtil.sendOtpEmail(email, newOtp);
                LOGGER.info("OTP resent to: " + email);
            } else {
                LOGGER.warning("Resend OTP: no active user found for email: " + email);
            }
        } catch (DAOException | IllegalStateException exception) {
            LOGGER.log(Level.SEVERE, "Failed to resend OTP to: " + email, exception);
            // Fall through – don't expose the failure to the client; just redirect
        }

        String encodedEmail = URLEncoder.encode(email, StandardCharsets.UTF_8);
        response.sendRedirect(request.getContextPath() + "/verify-otp?email=" + encodedEmail + "&resent=true");
    }

    // ----------------------------------------------------------------
    // Private – safely read and normalise the email parameter
    // ----------------------------------------------------------------

    private String resolveEmail(HttpServletRequest request) {
        // The email is in the query string for GET and in the POST body for resend.
        // Always prefer the POST body value when present.
        String raw = request.getParameter("email");
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String normalised = ValidationUtil.normalizeEmail(raw);
        return (normalised == null || normalised.isBlank()) ? null : normalised;
    }
}
