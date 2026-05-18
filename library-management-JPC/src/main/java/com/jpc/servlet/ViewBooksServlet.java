package com.jpc.servlet;

import com.jpc.dao.BookDAO;
import com.jpc.dao.DAOException;
import com.jpc.dao.TransactionDAO;
import com.jpc.dao.UserDAO;
import com.jpc.model.Book;
import com.jpc.model.Transaction;
import com.jpc.model.User;
import com.jpc.util.ValidationUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/books")
public class ViewBooksServlet extends AuthenticatedServlet {

    private static final String BOOKS_VIEW = "/books.jsp";
    private final BookDAO bookDAO = new BookDAO();
    private final TransactionDAO transactionDAO = new TransactionDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Long userId = requireAuthenticatedUserId(request, response);
        if (userId == null) return;

        boolean isAdmin = Boolean.TRUE.equals(request.getSession(false).getAttribute("isAdmin"));

        try {
            List<Book> books = bookDAO.findAllActive();
            request.setAttribute("books", books);

            // ── User's own active (unreturned) loans ─────────────────────
            List<Transaction> myLoans = transactionDAO.findByUserId(userId).stream()
                    .filter(tx -> tx.getReturnedAt() == null)
                    .collect(Collectors.toList());
            request.setAttribute("myLoans", myLoans);

            // ── Overdue flag so JSP can warn user ────────────────────────
            boolean hasOverdue = myLoans.stream()
                    .anyMatch(tx -> tx.getDueAt() != null && tx.getDueAt().isBefore(LocalDateTime.now()));
            request.setAttribute("hasOverdue", hasOverdue);

            // ── Admin: all users' loans grouped by user ───────────────────
            if (isAdmin) {
                List<Transaction> allLoans = transactionDAO.findAll().stream()
                        .filter(tx -> tx.getReturnedAt() == null)
                        .collect(Collectors.toList());

                List<User> allUsers = userDAO.findAllUsers();
                // Map userId → User for display
                Map<Long, User> userMap = allUsers.stream()
                        .collect(Collectors.toMap(User::getId, u -> u));

                // Group active loans by userId (preserve insertion order)
                Map<Long, List<Transaction>> loansByUser = allLoans.stream()
                        .collect(Collectors.groupingBy(Transaction::getUserId, LinkedHashMap::new, Collectors.toList()));

                request.setAttribute("loansByUser", loansByUser);
                request.setAttribute("userMap", userMap);
            }

            request.setAttribute("message", ValidationUtil.normalizeOptional(request.getParameter("message")));
            request.setAttribute("errorMessage", ValidationUtil.normalizeOptional(request.getParameter("error")));
            forwardToView(request, response, BOOKS_VIEW);

        } catch (DAOException exception) {
            throw new ServletException("Unable to load books.", exception);
        }
    }
}
