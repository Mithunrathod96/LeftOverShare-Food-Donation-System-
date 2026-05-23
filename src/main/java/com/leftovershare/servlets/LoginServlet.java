package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.*;
import com.leftovershare.utill.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/Login.jsp?role=admin");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        // ✅ Immediate Admin Bypass
        if ("admin".equalsIgnoreCase(role) && "admin".equalsIgnoreCase(username) && "admin".equalsIgnoreCase(password)) {
            HttpSession session = request.getSession(true);
            session.setAttribute("username", "Admin");
            session.setAttribute("role", "admin");
            session.setAttribute("userId", 0);
            session.setAttribute("chatId", "ADMIN_0");
            response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
            return;
        }

        if (username == null || password == null || role == null) {
            safeRedirect(response, "index.jsp?error=Missing+credentials");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {
            String sql;
            PreparedStatement stmt;

            if ("delivery".equalsIgnoreCase(role)) {
                sql = "SELECT id, username FROM delivery_partners WHERE username = ? AND password = ?";
                stmt = conn.prepareStatement(sql);
                stmt.setString(1, username);
                stmt.setString(2, password);
            } else {
                sql = "SELECT id, username FROM users WHERE username = ? AND password = ? AND role = ?";
                stmt = conn.prepareStatement(sql);
                stmt.setString(1, username);
                stmt.setString(2, password);
                stmt.setString(3, role);
            }

            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                int userId = rs.getInt("id");
                String actualUsername = rs.getString("username");

                HttpSession session = request.getSession();
                session.setAttribute("username", actualUsername);
                session.setAttribute("role", role.toLowerCase());
                session.setAttribute("userId", userId);

             // ✅ Unified chatId creation
                String rolePrefix;
                switch (role.toLowerCase()) {
                    case "user": rolePrefix = "USER"; break;
                    case "ngo": rolePrefix = "NGO"; break;
                    case "delivery": rolePrefix = "DP"; break;
                    case "admin": rolePrefix = "ADMIN"; break;
                    default: rolePrefix = "UNKNOWN"; break;
                }
                String chatId = rolePrefix + "_" + userId;
                session.setAttribute("chatId", chatId);

                // ✅ Set targetId for chat.jsp (optional but useful)
                session.setAttribute("targetId", chatId); // can be used to pre-fill targetId if chatting with self

                // ✅ Extra role-based attributes for chat
                if ("ngo".equalsIgnoreCase(role)) {
                    session.setAttribute("ngoId", userId);
                    session.setAttribute("ngoUsername", actualUsername);
                }

                if ("delivery".equalsIgnoreCase(role)) {
                    session.setAttribute("deliveryPartnerId", userId);
                    session.setAttribute("deliveryUsername", actualUsername);

                    // Fetch delivery partner's coin balance safely
                    try (PreparedStatement coinStmt = conn.prepareStatement(
                            "SELECT coins_balance FROM delivery_partners WHERE username = ?")) {
                        coinStmt.setString(1, actualUsername);
                        ResultSet coinRs = coinStmt.executeQuery();
                        if (coinRs.next()) {
                            int coinsBalance = coinRs.getInt("coins_balance");
                            session.setAttribute("coinsBalance", coinsBalance);
                        }
                        coinRs.close();
                    } catch (SQLException coinEx) {
                        log("Error fetching coin balance", coinEx);
                    }
                }

                // ✅ Role-based dashboard redirection
                switch (role.toLowerCase()) {
                    case "user":
                        safeRedirect(response, "userDashboard.jsp");
                        break;
                    case "ngo":
                        safeRedirect(response, "ngoDashboard.jsp");
                        break;
                    case "admin":
                        safeRedirect(response, "adminDashboard.jsp");
                        break;
                    case "delivery":
                        safeRedirect(response, "deliveryDashboard.jsp");
                        break;
                    default:
                        safeRedirect(response, "index.jsp?error=Unknown+Role");
                        break;
                }

            } else {
                // Invalid login case
                request.setAttribute("error", "Invalid username, password, or role.");
                try {
                    request.getRequestDispatcher("index.jsp").forward(request, response);
                } catch (Exception forwardEx) {
                    log("Forward failed", forwardEx);
                    safeRedirect(response, "index.jsp?error=Login+failed");
                }
            }

        } catch (SQLException e) {
            log("Database error during login", e);
            safeRedirect(response, "index.jsp?error=Database+error");
        }
    }

    private void safeRedirect(HttpServletResponse response, String location) {
        try {
            response.sendRedirect(location);
        } catch (IOException ioe) {
            log("Redirect failed", ioe);
        }
    }
}
