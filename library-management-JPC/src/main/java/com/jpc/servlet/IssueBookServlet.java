package com.jpc.servlet;

import com.jpc.dao.BookDAO;
import com.jpc.dao.DAOException;
import com.jpc.dao.TransactionDAO;
import com.jpc.model.Book;
import com.jpc.model.Transaction;
import com.jpc.util.ValidationUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.List;

@WebServlet("/books/issue")
public class IssueBookServlet extends AuthenticatedServlet {

    private static final int DEFAULT_LOAN_DAYS = 14;

    private final BookDAO bookDAO = new BookDAO();
    private final TransactionDAO transactionDAO = new TransactionDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Long userId = requireAuthenticatedUserId(request, response);
        if (userId == null) return;

        Long bookId = parsePositiveLong(request.getParameter("bookId"));
        if (bookId == null) {
            redirectWithQuery(request, response, "/books", "error", "Invalid book selected.");
            return;
        }

        try {
            // ── Block if user has an overdue unreturned book ──────────────
            List<Transaction> active = transactionDAO.findByUserId(userId);
            boolean hasOverdue = active.stream().anyMatch(tx ->
                    tx.getReturnedAt() == null
                    && tx.getDueAt() != null
                    && tx.getDueAt().isBefore(LocalDateTime.now()));

            if (hasOverdue) {
                redirectWithQuery(request, response, "/books", "error",
                        "You have an overdue book. Please return it (with fine) before borrowing a new one.");
                return;
            }

            // ── Validate book ─────────────────────────────────────────────
            Book book = bookDAO.findById(bookId)
                    .filter(Book::isActive)
                    .orElse(null);
            if (book == null) {
                redirectWithQuery(request, response, "/books", "error", "Book not found.");
                return;
            }
            if (book.getAvailableCopies() <= 0) {
                redirectWithQuery(request, response, "/books", "error", "This book has no available copies.");
                return;
            }

            // ── Due date: user-supplied or default 14 days ────────────────
            LocalDateTime dueAt = ValidationUtil.parseDueDateAtEndOfDay(request.getParameter("dueDate"));
            if (dueAt == null) {
                dueAt = LocalDateTime.now().plusDays(DEFAULT_LOAN_DAYS)
                        .withHour(23).withMinute(59).withSecond(59).withNano(0);
            }

            String notes = ValidationUtil.normalizeOptional(request.getParameter("notes"));
            Transaction tx = transactionDAO.issueBook(userId, bookId, dueAt, notes);
            redirectWithQuery(request, response, "/books", "message",
                    "\"" + book.getTitle() + "\" borrowed! Due by " +
                    tx.getDueAt().toLocalDate() + ". Transaction #" + tx.getId());

        } catch (DAOException e) {
            if (e.getMessage() != null && e.getMessage().contains("No available copies")) {
                redirectWithQuery(request, response, "/books", "error", "This book has no available copies.");
            } else {
                redirectWithQuery(request, response, "/books", "error", "Unable to borrow book. Please try again.");
            }
        }
    }
}
