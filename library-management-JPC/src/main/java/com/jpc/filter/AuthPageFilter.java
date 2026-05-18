package com.jpc.filter;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;

@WebFilter(urlPatterns = {"/dashboard.jsp", "/books.jsp"})
public class AuthPageFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);

        boolean authenticated = false;
        if (session != null && Boolean.TRUE.equals(session.getAttribute("authenticated"))) {
            Object userIdObj = session.getAttribute("userId");
            if (userIdObj instanceof Number) {
                Number userId = (Number) userIdObj;
                authenticated = userId.longValue() > 0L;
            }
        }

        if (!authenticated) {
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login?session=expired");
            return;
        }

        chain.doFilter(request, response);
    }
}
