package com.leftovershare.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.leftovershare.dao.NotificationDAO;
import com.leftovershare.model.Notification;
import com.leftovershare.utill.DBUtil;

@WebServlet(name = "NotificationsServlet", urlPatterns = {"/api/notifications"})
public class NotificationsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (int) session.getAttribute("userId");

        try {
            // ✅ Fetch unread notifications
            List<Notification> notifications = NotificationDAO.getUnreadNotificationsByUserId(userId);

            // ✅ Mark them as READ right after fetching
            try (var conn = DBUtil.getConnection()) {
                NotificationDAO dao = new NotificationDAO(conn);
                dao.markAllRead(userId);
            }

            // ✅ Pass to JSP
            request.setAttribute("notifications", notifications);

            // ✅ Forward to page
            request.getRequestDispatcher("/notifications.jsp").forward(request, response);

        } catch (SQLException e) {
            throw new ServletException("Error fetching notifications", e);
        }
    }
} 