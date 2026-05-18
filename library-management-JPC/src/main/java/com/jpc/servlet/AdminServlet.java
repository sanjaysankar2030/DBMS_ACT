package com.jpc.servlet;

import com.jpc.dao.DAOException;
import com.jpc.dao.UserDAO;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Admin-only endpoint to manage user roles and active status.
 * All requests are blocked for non-admin sessions.
 */
@WebServlet("/admin/users")
public class AdminServlet extends AuthenticatedServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long requesterId = requireAuthenticatedUserId(request, response);
        if (requesterId == null) return;

        // Only admins may use this endpoint
        Boolean isAdmin = (Boolean) request.getSession(false).getAttribute("isAdmin");
        if (!Boolean.TRUE.equals(isAdmin)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required.");
            return;
        }

        String action = request.getParameter("action");
        Long targetId = parsePositiveLong(request.getParameter("userId"));

        if (targetId == null) {
            redirectWithQuery(request, response, "/dashboard", "error", "Invalid user ID.");
            return;
        }

        // Prevent admin from demoting themselves
        if (targetId == requesterId && "setRole".equals(action)) {
            redirectWithQuery(request, response, "/dashboard", "error", "You cannot change your own role.");
            return;
        }

        try {
            if ("setRole".equals(action)) {
                String role = "ADMIN".equals(request.getParameter("role")) ? "ADMIN" : "USER";
                userDAO.setUserRole(targetId, role);
                redirectWithQuery(request, response, "/dashboard", "message", "User role updated to " + role + ".");
            } else if ("toggleActive".equals(action)) {
                boolean active = "true".equals(request.getParameter("active"));
                userDAO.setUserActive(targetId, active);
                String status = active ? "enabled" : "disabled";
                redirectWithQuery(request, response, "/dashboard", "message", "User account " + status + ".");
            } else {
                redirectWithQuery(request, response, "/dashboard", "error", "Unknown action.");
            }
        } catch (DAOException exception) {
            throw new ServletException("Admin action failed.", exception);
        }
    }
}
