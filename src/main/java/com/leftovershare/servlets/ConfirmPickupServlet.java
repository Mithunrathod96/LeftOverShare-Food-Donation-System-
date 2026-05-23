package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.*;

import com.leftovershare.utill.DBUtil;
import com.leftovershare.utill.EmailUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.RequestDispatcher;

@WebServlet("/ConfirmPickupServlet")
public class ConfirmPickupServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String donationId = request.getParameter("donationId");

        if (donationId == null || donationId.trim().isEmpty()) {
            response.sendRedirect("deliveryDashboard.jsp?msg=invalid");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {

            // 1️⃣ Get donor and NGO usernames + quantity + delivery partner ID
            PreparedStatement infoStmt = conn.prepareStatement(
                "SELECT donor_username, accepted_by, quantity, delivery_partner_id FROM donations WHERE id = ?");
            infoStmt.setString(1, donationId);
            ResultSet infoRs = infoStmt.executeQuery();

            if (infoRs.next()) {
                String donorUsername = infoRs.getString("donor_username");
                String ngoUsername = infoRs.getString("accepted_by");
                String quantityStr = infoRs.getString("quantity");
                int deliveryPartnerId = infoRs.getInt("delivery_partner_id");

                // 2️⃣ Fetch emails
                String donorEmail = getEmail(conn, "users", donorUsername);
                String ngoEmail = getEmail(conn, "users", ngoUsername);

                // 🔍 Fetch NGO user ID for review link
                int reviewerId = getUserId(conn, ngoUsername);

                // 3️⃣ Compose and send emails
                String subject = "Donation Pickup Confirmed ✅";
                String message = "Donation ID " + donationId + " has been successfully picked up.\n\n" +
                                 "Thank you for being part of LeftoverShare. Your contribution helps reduce food waste and support those in need.";

                if (donorEmail != null) {
                    EmailUtil.sendEmail(donorEmail, subject, message);
                }

                if (ngoEmail != null) {
                    // 🔄 Fetch delivery partner name
                    String deliveryPartnerName = getDeliveryPartnerName(conn, deliveryPartnerId);

                    // 🔗 Generate review link with reviewerId
                    String reviewLink = "http://localhost:8082/LeftOverShare/ReviewForm.jsp?donationId=" + donationId +
                                        "&revieweeId=" + deliveryPartnerId +
                                        "&reviewerId=" + reviewerId;

                    String ngoMessage = "Donation ID " + donationId + " has been successfully picked up by " +
                                        deliveryPartnerName + ".\n\n" +
                                        "We’d love your feedback to help build trust:\n" +
                                        reviewLink + "\n\n" +
                                        "Thank you for being part of LeftoverShare.";

                    EmailUtil.sendEmail(ngoEmail, subject, ngoMessage);
                }

                // 4️⃣ Calculate coins and update delivery partner balance
                int quantity = extractNumericValue(quantityStr);
                int coinsEarned = quantity * 10;

                PreparedStatement updateCoins = conn.prepareStatement(
                    "UPDATE delivery_partners SET coins_balance = coins_balance + ? WHERE id = ?");
                updateCoins.setInt(1, coinsEarned);
                updateCoins.setInt(2, deliveryPartnerId);
                updateCoins.executeUpdate();

                // 5️⃣ Fetch updated coin balance
                PreparedStatement coinStmt = conn.prepareStatement(
                    "SELECT coins_balance FROM delivery_partners WHERE id = ?");
                coinStmt.setInt(1, deliveryPartnerId);
                ResultSet coinRs = coinStmt.executeQuery();

                int updatedBalance = 0;
                if (coinRs.next()) {
                    updatedBalance = coinRs.getInt("coins_balance");
                }

                HttpSession session = request.getSession();
                session.setAttribute("coinsBalance", updatedBalance);

                // ✅ 6️⃣ Redirect to NGO delivery location view instead of dashboard
                String deliveryCoords = getNGODeliveryCoords(conn, ngoUsername);
                request.setAttribute("deliveryCoords", deliveryCoords);
                request.setAttribute("coinsEarned", coinsEarned);
                request.setAttribute("donationId", donationId);

                RequestDispatcher dispatcher = request.getRequestDispatcher("ngoDeliveryLocation.jsp");
                dispatcher.forward(request, response);
                return;

            } else {
                response.sendRedirect("deliveryDashboard.jsp?msg=notFound");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("deliveryDashboard.jsp?msg=error");
        }
    }

    private String getEmail(Connection conn, String table, String username) throws SQLException {
        PreparedStatement ps = conn.prepareStatement("SELECT email FROM " + table + " WHERE username = ?");
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        return rs.next() ? rs.getString("email") : null;
    }

    private int extractNumericValue(String quantityStr) {
        try {
            return Integer.parseInt(quantityStr.replaceAll("[^0-9]", ""));
        } catch (Exception e) {
            return 1;
        }
    }

    private String getDeliveryPartnerName(Connection conn, int id) throws SQLException {
        PreparedStatement ps = conn.prepareStatement("SELECT name FROM delivery_partners WHERE id = ?");
        ps.setInt(1, id);
        ResultSet rs = ps.executeQuery();
        return rs.next() ? rs.getString("name") : "your delivery partner";
    }

    private int getUserId(Connection conn, String username) throws SQLException {
        PreparedStatement ps = conn.prepareStatement("SELECT id FROM users WHERE username = ?");
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        return rs.next() ? rs.getInt("id") : -1;
    }

    // ✅ Helper to fetch NGO delivery coordinates from address field
    private String getNGODeliveryCoords(Connection conn, String username) throws SQLException {
        PreparedStatement ps = conn.prepareStatement("SELECT address FROM users WHERE username = ?");
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        return rs.next() ? rs.getString("address") : "13.0400593,77.5873932"; // fallback if missing
    }
}
