package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;

import com.leftovershare.dao.NotificationDAO;
import com.leftovershare.model.FoodCategory;
import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/DonateFoodServlet")
public class DonateFoodServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String donorUsername = (session != null) ? (String) session.getAttribute("username") : null;

        if (donorUsername == null) {
            response.sendRedirect("index.jsp?error=sessionExpired");
            return;
        }

        String foodName = request.getParameter("foodName");
        String quantity = request.getParameter("quantity");
        String location = request.getParameter("location");
        String categoryParam = request.getParameter("category");
        String co2SavedParam = request.getParameter("co2Saved");

        // Basic validation
        if (foodName == null || foodName.isEmpty() ||
            quantity == null || quantity.isEmpty() ||
            location == null || location.isEmpty() ||
            categoryParam == null || categoryParam.isEmpty()) {
            
            response.sendRedirect("donateFood.jsp?status=missingFields");
            return;
        }

        double co2Saved = 0.0;
        try {
            if (co2SavedParam != null && !co2SavedParam.isEmpty()) {
                co2Saved = Double.parseDouble(co2SavedParam);
            }
        } catch (NumberFormatException e) {
            co2Saved = 0.0; // fallback
        }

        try (Connection conn = DBUtil.getConnection()) {
            FoodCategory category;
            try {
                category = FoodCategory.valueOf(categoryParam.toUpperCase());
            } catch (IllegalArgumentException ex) {
                response.sendRedirect("donateFood.jsp?status=invalidCategory");
                return;
            }

            // Calculate expiry time from enum logic
            Timestamp expiryTime = category.calculateExpiry();

            String sql = "INSERT INTO donations (donor_username, food_name, quantity, location, expiry_time, status, category, co2_saved) "
                       + "VALUES (?, ?, ?, ?, ?, 'Available', ?, ?)";

            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, donorUsername);
                stmt.setString(2, foodName);
                stmt.setString(3, quantity);
                stmt.setString(4, location);
                stmt.setTimestamp(5, expiryTime);
                stmt.setString(6, category.name());
                stmt.setDouble(7, co2Saved);

                int rows = stmt.executeUpdate();

                if (rows > 0) {
                    // ✅ Donation success → Update gamification + CO₂ stats
                    updateGamification(conn, donorUsername, co2Saved);
                    response.sendRedirect("donateFood.jsp?donation=success");
                } else {
                    response.sendRedirect("donateFood.jsp?status=fail");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("donateFood.jsp?status=error");
        }
    }

    /**
     * Updates streaks, donation count, meals saved, CO₂ saved, and awards badges.
     */
    private void updateGamification(Connection conn, String donorUsername, double co2Saved) throws SQLException {
        String select = "SELECT id, donation_streak, last_donation_date, total_donations, meals_saved, co2_saved_total "
                      + "FROM users WHERE username=?";
        PreparedStatement ps = conn.prepareStatement(select);
        ps.setString(1, donorUsername);
        ResultSet rs = ps.executeQuery();

        if (!rs.next()) return;

        int userId = rs.getInt("id");
        int streak = rs.getInt("donation_streak");
        int totalDonations = rs.getInt("total_donations");
        int mealsSaved = rs.getInt("meals_saved");
        double totalCo2Saved = rs.getDouble("co2_saved_total");
        Date lastDonationDate = rs.getDate("last_donation_date");

        LocalDate today = LocalDate.now();
        LocalDate lastDate = (lastDonationDate != null) ? lastDonationDate.toLocalDate() : null;

        // --- Update streak ---
        if (lastDate == null || !lastDate.equals(today)) {
            if (lastDate != null && lastDate.plusDays(1).equals(today)) {
                streak++; // consecutive day
            } else {
                streak = 1; // reset
            }
        }

        // --- Update totals ---
        totalDonations++;
        mealsSaved += 5; // assume 1 donation saves 5 meals
        totalCo2Saved += co2Saved;

        // Save back
        String update = "UPDATE users SET donation_streak=?, last_donation_date=?, total_donations=?, meals_saved=?, co2_saved_total=? WHERE id=?";
        PreparedStatement ps2 = conn.prepareStatement(update);
        ps2.setInt(1, streak);
        ps2.setDate(2, java.sql.Date.valueOf(today));
        ps2.setInt(3, totalDonations);
        ps2.setInt(4, mealsSaved);
        ps2.setDouble(5, totalCo2Saved);
        ps2.setInt(6, userId);
        ps2.executeUpdate();

        // --- Award Badges ---
        if (totalDonations == 1) awardBadge(conn, userId, "First Donation 🎉");
        if (totalDonations == 10) awardBadge(conn, userId, "Generous Giver 💖 (10 Donations)");
        if (totalDonations == 50) awardBadge(conn, userId, "Super Donor ⭐ (50 Donations)");
        if (mealsSaved >= 100) awardBadge(conn, userId, "100 Meals Saved 🍲");
        if (mealsSaved >= 500) awardBadge(conn, userId, "500 Meals Saved 🥘");
        if (streak == 7) awardBadge(conn, userId, "Weekly Rescuer 🔥");
        if (streak == 30) awardBadge(conn, userId, "Hunger Hero 🏆");

        // --- Optional: CO₂ Badges ---
        if (totalCo2Saved >= 100) awardBadge(conn, userId, "100kg CO₂ Saved 🌍");
        if (totalCo2Saved >= 500) awardBadge(conn, userId, "500kg CO₂ Saved 🌿");
        if (totalCo2Saved >= 1000) awardBadge(conn, userId, "1 Tonne CO₂ Hero 💚");
    }

    private void awardBadge(Connection conn, int userId, String badgeName) throws SQLException {
        // Prevent duplicate badge
        String check = "SELECT COUNT(*) FROM user_badges WHERE user_id=? AND badge_name=?";
        PreparedStatement ps = conn.prepareStatement(check);
        ps.setInt(1, userId);
        ps.setString(2, badgeName);
        ResultSet rs = ps.executeQuery();
        rs.next();
        if (rs.getInt(1) > 0) return;

        // Insert badge
        String insert = "INSERT INTO user_badges(user_id, badge_name) VALUES(?, ?)";
        PreparedStatement ps2 = conn.prepareStatement(insert);
        ps2.setInt(1, userId);
        ps2.setString(2, badgeName);
        ps2.executeUpdate();

        // Optional: send notification
        NotificationDAO.send(userId, "🏅 Badge Unlocked!", "You earned the '" + badgeName + "' badge!");
    }
}
