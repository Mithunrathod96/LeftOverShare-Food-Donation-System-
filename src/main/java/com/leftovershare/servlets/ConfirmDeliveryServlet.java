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

@WebServlet("/ConfirmDeliveryServlet")
public class ConfirmDeliveryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // CO2 factor (kg CO2 saved per kg of food donated)
    private static final double CO2_FACTOR = 2.5;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int assignmentId = Integer.parseInt(request.getParameter("assignmentId"));

        try (Connection conn = DBUtil.getConnection()) {

            // ✅ First get donationId and weight
            String fetchSql = "SELECT d.id AS donation_id, d.weight " +
                              "FROM delivery_assignment da " +
                              "JOIN donations d ON da.donation_id = d.id " +
                              "WHERE da.id = ?";
            try (PreparedStatement ps = conn.prepareStatement(fetchSql)) {
                ps.setInt(1, assignmentId);
                var rs = ps.executeQuery();

                if (rs.next()) {
                    int donationId = rs.getInt("donation_id");
                    double weight = rs.getDouble("weight");
                    double co2Saved = weight * CO2_FACTOR;

                    // ✅ Update delivery_assignment
                    String updateAssignment = "UPDATE delivery_assignment " +
                                              "SET status='DELIVERED', confirmed=1 " +
                                              "WHERE id=?";
                    try (PreparedStatement psUpdate = conn.prepareStatement(updateAssignment)) {
                        psUpdate.setInt(1, assignmentId);
                        psUpdate.executeUpdate();
                    }

                    // ✅ Update donations table
                    String updateDonation = "UPDATE donations " +
                                            "SET status='DELIVERED', co2_saved=? " +
                                            "WHERE id=?";
                    try (PreparedStatement psDonation = conn.prepareStatement(updateDonation)) {
                        psDonation.setDouble(1, co2Saved);
                        psDonation.setInt(2, donationId);
                        psDonation.executeUpdate();
                    }

                    // ✅ Redirect to success page
                    request.setAttribute("message", "Delivery confirmed successfully! ✅");
                    request.setAttribute("co2Saved", co2Saved);
                    request.getRequestDispatcher("success.jsp").forward(request, response);
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("message", "Error confirming delivery ❌");
            request.getRequestDispatcher("error.jsp").forward(request, response);
        }
    }
}
