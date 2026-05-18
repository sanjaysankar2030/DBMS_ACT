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

@WebServlet("/dashboard")
public class DashboardServlet extends AuthenticatedServlet {

    private static final String DASHBOARD_VIEW = "/dashboard.jsp";

    private final BookDAO bookDAO = new BookDAO();
    private final TransactionDAO transactionDAO = new TransactionDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Long userId = requireAuthenticatedUserId(request, response);
        if (userId == null) {
            return;
        }

        boolean isAdmin = Boolean.TRUE.equals(request.getSession(false).getAttribute("isAdmin"));

        try {
            List<Book> books = bookDAO.findAllActive();
            List<Transaction> transactions = isAdmin
                    ? transactionDAO.findAll()
                    : transactionDAO.findByUserId(userId);

            List<Transaction> myTransactions = isAdmin
                    ? transactionDAO.findByUserId(userId)
                    : transactions;

            long activeLoans = myTransactions.stream()
                    .filter(this::isOpenTransaction)
                    .count();
            long overdueReturns = myTransactions.stream()
                    .filter(this::isOverdueTransaction)
                    .count();

            request.setAttribute("booksCount", books.size());
            request.setAttribute("availableBooks", books.stream().mapToInt(Book::getAvailableCopies).sum());
            request.setAttribute("activeLoans", activeLoans);
            request.setAttribute("pendingReturns", overdueReturns);
            request.setAttribute("recentTransactions", myTransactions); // Full history instead of limit 5
            
            // Active loans for easy return on home tab
            List<Transaction> myActiveLoans = myTransactions.stream()
                    .filter(tx -> tx.getReturnedAt() == null)
                    .collect(Collectors.toList());
            request.setAttribute("myActiveLoans", myActiveLoans);

            request.setAttribute("message", ValidationUtil.normalizeOptional(request.getParameter("message")));
            request.setAttribute("errorMessage", ValidationUtil.normalizeOptional(request.getParameter("error")));

            if (isAdmin) {
                List<User> allUsers = userDAO.findAllUsers();
                request.setAttribute("allUsers", allUsers);
                request.setAttribute("totalUsers", allUsers.size());
                request.setAttribute("totalLoans", transactions.size());
                long systemActiveLoans = transactions.stream().filter(this::isOpenTransaction).count();
                request.setAttribute("systemActiveLoans", systemActiveLoans);
                
                // Group active loans by user for the admin tab
                List<Transaction> allActiveLoans = transactions.stream()
                        .filter(tx -> tx.getReturnedAt() == null)
                        .collect(Collectors.toList());

                Map<Long, User> userMap = allUsers.stream()
                        .collect(Collectors.toMap(User::getId, u -> u));

                Map<Long, List<Transaction>> loansByUser = allActiveLoans.stream()
                        .collect(Collectors.groupingBy(Transaction::getUserId, LinkedHashMap::new, Collectors.toList()));

                request.setAttribute("loansByUser", loansByUser);
                request.setAttribute("userMap", userMap);
            }

            forwardToView(request, response, DASHBOARD_VIEW);
        } catch (DAOException exception) {
            throw new ServletException("Unable to load dashboard.", exception);
        }
    }


    private boolean isOpenTransaction(Transaction transaction) {
        return transaction.getReturnedAt() == null
                && ("BORROWED".equalsIgnoreCase(transaction.getStatus())
                || "OVERDUE".equalsIgnoreCase(transaction.getStatus()));
    }

    private boolean isOverdueTransaction(Transaction transaction) {
        return transaction.getReturnedAt() == null
                && transaction.getDueAt() != null
                && transaction.getDueAt().isBefore(LocalDateTime.now());
    }
}
