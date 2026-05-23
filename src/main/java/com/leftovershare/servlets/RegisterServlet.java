package com.leftovershare.servlets;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String role = request.getParameter("role");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String vehicleNumber = request.getParameter("vehicleNumber"); // for delivery partners

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        // Basic validation
        if (username == null || password == null || role == null || username.isEmpty() || password.isEmpty()) {
            out.println("<script>alert('Missing required fields.'); window.location.href='Register.jsp';</script>");
            return;
        }

        if ("delivery".equalsIgnoreCase(role) && (vehicleNumber == null || vehicleNumber.isEmpty())) {
            out.println("<script>alert('Vehicle number is required for delivery partners.'); window.location.href='Register.jsp';</script>");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {
            String sql;
            PreparedStatement stmt;

            if ("delivery".equalsIgnoreCase(role)) {
                sql = "INSERT INTO delivery_partners (username, password, name, phone, email, status) VALUES (?, ?, ?, ?, ?, 'Active')";
                stmt = conn.prepareStatement(sql);
                stmt.setString(1, username);
                stmt.setString(2, password);
                stmt.setString(3, request.getParameter("name"));
                stmt.setString(4, request.getParameter("phone"));
                stmt.setString(5, request.getParameter("email"));
            } else {
                // Insert into users table with profile fields
                sql = "INSERT INTO users (username, password, role, name, phone, email) VALUES (?, ?, ?, ?, ?, ?)";
                stmt = conn.prepareStatement(sql);
                stmt.setString(1, username);
                stmt.setString(2, password);
                stmt.setString(3, role);
                stmt.setString(4, request.getParameter("name"));
                stmt.setString(5, request.getParameter("phone"));
                stmt.setString(6, request.getParameter("email"));
            }

            int rowsInserted = stmt.executeUpdate();

            out.println("<script type='text/javascript'>");
            if (rowsInserted > 0) {
                out.println("alert('Registered Successfully!');");
                out.println("window.location.href = 'Login.jsp?role=" + role + "';");
            } else {
                out.println("alert('Registration failed. Try again.');");
                out.println("window.location.href = 'Register.jsp';");
            }
            out.println("</script>");

        } catch (Exception e) {
            e.printStackTrace();
            out.println("<script type='text/javascript'>");
            out.println("alert('Something went wrong: " + e.getMessage().replace("'", "") + "');");
            out.println("window.location.href = 'Register.jsp';");
            out.println("</script>");
        }
    }
}
