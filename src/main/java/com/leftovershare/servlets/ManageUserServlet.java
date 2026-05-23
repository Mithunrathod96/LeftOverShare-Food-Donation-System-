package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ManageUserServlet")
public class ManageUserServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("userId"));
        String action = request.getParameter("action");

        try (Connection conn = DBUtil.getConnection()) {
            if ("Ban".equals(action)) {
                PreparedStatement stmt = conn.prepareStatement("UPDATE users SET status = 'banned' WHERE id = ?");
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            } else if ("Delete".equals(action)) {
                PreparedStatement stmt = conn.prepareStatement("DELETE FROM users WHERE id = ?");
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect("manageUsers.jsp");
    }
}
