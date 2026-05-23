package com.leftovershare.servlets;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.leftovershare.dao.NotificationDAO;
import com.leftovershare.model.Notification;
import com.leftovershare.utill.DBUtil;

@WebServlet("/api/badge-notifications")
public class BadgeNotificationServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int userId = (int) session.getAttribute("userId");

        try {
            // ✅ Use the static helper
            List<Notification> unread = NotificationDAO.getUnreadNotificationsByUserId(userId);

            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < unread.size(); i++) {
                Notification n = unread.get(i);
                json.append("{")
                    .append("\"id\":").append(n.getId()).append(",")
                    .append("\"title\":\"").append(n.getTitle().replace("\"", "\\\"")).append("\",")
                    .append("\"message\":\"").append(n.getMessage().replace("\"", "\\\"")).append("\"")
                    .append("}");
                if (i < unread.size() - 1) json.append(",");
            }
            json.append("]");

            resp.setContentType("application/json");
            resp.getWriter().write(json.toString());

            // ✅ Mark as read (needs instance DAO with a connection)
            try (var conn = DBUtil.getConnection()) {
                NotificationDAO dao = new NotificationDAO(conn);
                for (Notification n : unread) {
                    dao.markAsRead(n.getId());
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
