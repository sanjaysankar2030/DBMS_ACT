package com.jpc.servlet;

import com.jpc.dao.DAOException;
import com.jpc.dao.TransactionDAO;
import com.jpc.model.Transaction;
import com.jpc.util.ValidationUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

@WebServlet("/books/return")
public class ReturnBookServlet extends AuthenticatedServlet {

    /** Fine rate in rupees per overdue day. */
    private static final BigDecimal FINE_PER_DAY = new BigDecimal("10");

    private final TransactionDAO transactionDAO = new TransactionDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Long userId = requireAuthenticatedUserId(request, response);
        if (userId == null) return;

        Long transactionId = parsePositiveLong(request.getParameter("transactionId"));
        if (transactionId == null) {
            redirectWithQuery(request, response, "/books", "error", "Invalid transaction.");
            return;
        }

        try {
            Transaction tx = transactionDAO.findById(transactionId).orElse(null);
            if (tx == null) {
                redirectWithQuery(request, response, "/books", "error", "Transaction not found.");
                return;
            }
            if (tx.getUserId() != userId.longValue()) {
                redirectWithQuery(request, response, "/books", "error",
                        "You can only return your own borrowed books.");
                return;
            }
            if (tx.getReturnedAt() != null || "RETURNED".equalsIgnoreCase(tx.getStatus())) {
                redirectWithQuery(request, response, "/books", "error",
                        "This book has already been returned.");
                return;
            }

            // ── Auto-calculate fine: ₹10 per overdue day ─────────────────
            LocalDateTime now = LocalDateTime.now();
            BigDecimal fine = BigDecimal.ZERO;
            long overdueDays = 0;

            if (tx.getDueAt() != null && now.isAfter(tx.getDueAt())) {
                overdueDays = ChronoUnit.DAYS.between(tx.getDueAt(), now);
                if (overdueDays < 1) overdueDays = 1; // at least 1 day if past due
                fine = FINE_PER_DAY.multiply(BigDecimal.valueOf(overdueDays));
            }

            String notes = ValidationUtil.normalizeOptional(request.getParameter("notes"));
            transactionDAO.returnBook(transactionId, now, fine, notes);

            String msg;
            if (overdueDays > 0) {
                msg = "Book returned. Fine: ₹" + fine + " (" + overdueDays + " overdue day"
                      + (overdueDays > 1 ? "s" : "") + " × ₹10/day). Transaction #" + transactionId;
            } else {
                msg = "Book returned on time! No fine. Transaction #" + transactionId;
            }
            redirectWithQuery(request, response, "/books", "message", msg);

        } catch (DAOException e) {
            redirectWithQuery(request, response, "/books", "error", "Unable to return the book right now.");
        }
    }
}
