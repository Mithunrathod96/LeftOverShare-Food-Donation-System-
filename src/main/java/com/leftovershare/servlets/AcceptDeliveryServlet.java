package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/AcceptDeliveryServlet")
public class AcceptDeliveryServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String donationId = request.getParameter("donationId");
        HttpSession session = request.getSession(false);
        String deliveryUsername = (session != null) ? (String) session.getAttribute("deliveryUsername") : null;

        if (deliveryUsername == null || donationId == null) {
            response.sendRedirect("deliveryLogin.jsp?msg=error");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {

            // 1️⃣ Get delivery partner ID and coin balance
            PreparedStatement dpStmt = conn.prepareStatement(
                "SELECT id, coins_balance FROM delivery_partners WHERE username = ?");
            dpStmt.setString(1, deliveryUsername);
            ResultSet dpRs = dpStmt.executeQuery();

            if (dpRs.next()) {
                int partnerId = dpRs.getInt("id");
                int coinsBalance = dpRs.getInt("coins_balance");

                // ✅ Store coin balance in session
                session.setAttribute("coinsBalance", coinsBalance);

                // 2️⃣ Update donation with delivery partner assignment
                PreparedStatement updateStmt = conn.prepareStatement(
                    "UPDATE donations SET delivery_partner_id = ?, delivery_status = 'Accepted_By_Partner' WHERE id = ? AND delivery_status = 'Pending'");
                updateStmt.setInt(1, partnerId);
                updateStmt.setString(2, donationId);

                int rows = updateStmt.executeUpdate();
                if (rows > 0) {
                    session.setAttribute("msg", "taskAccepted");

                    // 3️⃣ Fetch donor info and location from donations
                    PreparedStatement donorStmt = conn.prepareStatement(
                        "SELECT u.username, u.name, u.email, u.phone, u.address, d.location " +
                        "FROM users u JOIN donations d ON u.username = d.donor_username " +
                        "WHERE d.id = ?");
                    donorStmt.setString(1, donationId);
                    ResultSet donorRs = donorStmt.executeQuery();

                    if (donorRs.next()) {
                        request.setAttribute("donationId", donationId);
                        request.setAttribute("donorUsername", donorRs.getString("username")); // ✅ Added for voice call
                        request.setAttribute("donorName", donorRs.getString("name"));
                        request.setAttribute("donorEmail", donorRs.getString("email"));
                        request.setAttribute("donorPhone", donorRs.getString("phone"));
                        request.setAttribute("donorAddress", donorRs.getString("address"));
                        request.setAttribute("location", donorRs.getString("location"));

                        // ✅ Forward to showUserDetails.jsp
                        request.getRequestDispatcher("showUserDetails.jsp").forward(request, response);
                        return;
                    } else {
                        session.setAttribute("msg", "donorNotFound");
                    }

                } else {
                    session.setAttribute("msg", "alreadyTaken");
                }

            } else {
                session.setAttribute("msg", "partnerNotFound");
            }

            // Fallback redirect if not accepted
            response.sendRedirect("deliveryDashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("msg", "error");
            response.sendRedirect("deliveryDashboard.jsp");
        }
    }
}
