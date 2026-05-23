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

@WebServlet("/LoadDeliveryDashboardServlet")
public class LoadDeliveryDashboardServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String deliveryUsername = (session != null) ? (String) session.getAttribute("deliveryUsername") : null;

        if (deliveryUsername == null) {
            response.sendRedirect("deliveryLogin.jsp?msg=notLoggedIn");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {

            // 🔄 Fetch coins balance
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT id, coins_balance FROM delivery_partners WHERE username = ?");
            stmt.setString(1, deliveryUsername);
            ResultSet rs = stmt.executeQuery();

            int deliveryPartnerId = -1;
            int coinsBalance = 0;

            if (rs.next()) {
                coinsBalance = rs.getInt("coins_balance");
                deliveryPartnerId = rs.getInt("id");
                session.setAttribute("coinsBalance", coinsBalance);
            }

            // ✅ Calculate trust score
            if (deliveryPartnerId != -1) {
                PreparedStatement trustStmt = conn.prepareStatement(
                    "SELECT AVG(rating) * 20 + SUM(" +
                    "CASE WHEN tags LIKE '%On time%' THEN 5 ELSE 0 END + " +
                    "CASE WHEN tags LIKE '%Helpful%' THEN 5 ELSE 0 END + " +
                    "CASE WHEN tags LIKE '%Friendly%' THEN 3 ELSE 0 END) AS trust_score " +
                    "FROM (SELECT rating, tags FROM reviews WHERE reviewee_id = ? ORDER BY created_at DESC LIMIT 10) AS recent_reviews");

                trustStmt.setInt(1, deliveryPartnerId);
                ResultSet trustRs = trustStmt.executeQuery();

                int trustScore = 0;
                if (trustRs.next()) {
                    trustScore = trustRs.getInt("trust_score");
                }

                session.setAttribute("trustScore", trustScore);
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("coinsBalance", 0); // fallback
            session.setAttribute("trustScore", 0);   // fallback
        }

        response.sendRedirect("deliveryDashboard.jsp");
    }
}
