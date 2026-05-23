package com.leftovershare.servlets;
import java.io.IOException;
import java.sql.*;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/VerifyOtpServlet")
public class VerifyOtpServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String donationId = request.getParameter("donationId");
        String enteredOtp = request.getParameter("otp");
        HttpSession session = request.getSession();

        if (donationId == null || enteredOtp == null || enteredOtp.trim().isEmpty()) {
            response.sendRedirect("verifyOtp.jsp?donationId=" + donationId + "&msg=invalid");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {
            // Fetch stored OTP and donor info
            PreparedStatement ps = conn.prepareStatement(
                "SELECT otp_code, otp_verified, donor_username FROM donations WHERE id=?");
            ps.setString(1, donationId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String dbOtp = rs.getString("otp_code");
                boolean verified = rs.getBoolean("otp_verified");
                String donorUsername = rs.getString("donor_username");

                if (!verified && dbOtp != null && dbOtp.equals(enteredOtp)) {
                    // ✅ Mark OTP as verified and update delivery status
                    PreparedStatement updatePs = conn.prepareStatement(
                        "UPDATE donations SET otp_verified=true, delivery_status='Picked_Up', pickup_time=? WHERE id=?");
                    String timestamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
                    updatePs.setString(1, timestamp);
                    updatePs.setString(2, donationId);
                    updatePs.executeUpdate();

                    // Fetch donor details
                    PreparedStatement donorPs = conn.prepareStatement(
                        "SELECT username, email, phone, address FROM users WHERE username=?");
                    donorPs.setString(1, donorUsername);
                    ResultSet donorRs = donorPs.executeQuery();

                    if (donorRs.next()) {
                        request.setAttribute("donorName", donorRs.getString("username"));
                        request.setAttribute("donorEmail", donorRs.getString("email"));
                        request.setAttribute("donorPhone", donorRs.getString("phone"));
                        request.setAttribute("donorAddress", donorRs.getString("address"));
                        request.setAttribute("pickupTime", timestamp);

                        // ✅ Forward to JSP showing details
                        response.sendRedirect("confirmation.jsp?donationId=" + donationId);

                        return;
                    }
                }
            }

            // If OTP invalid
            response.sendRedirect("verifyOtp.jsp?donationId=" + donationId + "&msg=invalid");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("verifyOtp.jsp?donationId=" + donationId + "&msg=error");
        }
    }
}
