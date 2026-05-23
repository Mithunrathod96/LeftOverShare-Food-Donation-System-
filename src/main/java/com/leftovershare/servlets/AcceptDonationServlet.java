package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Random;

import com.leftovershare.utill.DBUtil;
import com.leftovershare.utill.EmailUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/AcceptDonationServlet")
public class AcceptDonationServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        String donationId = request.getParameter("donationId");
        HttpSession session = request.getSession(false);
        String ngoUsername = (session != null) ? (String) session.getAttribute("username") : null;

        if (ngoUsername == null || donationId == null || action == null) {
            safeRedirect(response, "ngoDashboard.jsp?msg=error");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {

            PreparedStatement checkStmt = conn.prepareStatement(
                    "SELECT donor_username, food_name FROM donations WHERE id = ? AND status = 'Available'");
            checkStmt.setString(1, donationId);
            ResultSet rs = checkStmt.executeQuery();

            if (!rs.next()) {
                session.setAttribute("msg", "error");
                safeRedirect(response, "ngoDashboard.jsp");
                return;
            }

            String donorUsername = rs.getString("donor_username");
            String foodName = rs.getString("food_name");
            rs.close();
            checkStmt.close();

            if ("Accept".equalsIgnoreCase(action)) {

                int otp = 100000 + new Random().nextInt(900000);

                PreparedStatement updateStmt = conn.prepareStatement(
                        "UPDATE donations SET status = 'ACCEPTED_BY_NGO', accepted_by = ?, otp_code = ?, otp_verified = false, delivery_status = 'Pending' WHERE id = ?");
                updateStmt.setString(1, ngoUsername);
                updateStmt.setString(2, String.valueOf(otp));
                updateStmt.setString(3, donationId);
                int rows = updateStmt.executeUpdate();
                updateStmt.close();

                if (rows > 0) {
                    try {
                        PreparedStatement donorStmt = conn.prepareStatement(
                                "SELECT name, email, phone, address FROM users WHERE username = ?");
                        donorStmt.setString(1, donorUsername);
                        ResultSet donorRs = donorStmt.executeQuery();
                        if (donorRs.next()) {
                            String donorName = donorRs.getString("name");
                            String donorEmail = donorRs.getString("email");
                            String donorPhone = donorRs.getString("phone");
                            String donorAddress = donorRs.getString("address");

                            session.setAttribute("donorAlert", "Donor Info:\nName: " + donorName +
                                    "\nPhone: " + donorPhone +
                                    "\nEmail: " + donorEmail +
                                    "\nAddress: " + donorAddress +
                                    "\nOTP: " + otp);

                            session.setAttribute("acceptedDonationId", donationId);

                            String subject = "Your OTP for LeftoverShare Donation Verification";
                            String message = "Dear " + donorUsername + ",\n\n" +
                                    "Your donation '" + foodName + "' was accepted by NGO: " + ngoUsername + ".\n" +
                                    "Please share this OTP with the delivery partner during pickup:\n\n" +
                                    otp + "\n\n" +
                                    "Thank you for using LeftoverShare!";
                            if (donorEmail != null && !donorEmail.trim().isEmpty()) {
                                EmailUtil.sendEmail(donorEmail, subject, message);
                            } else {
                                log("Donor email is null or empty, skipping email notification.");
                            }
                        }
                        donorRs.close();
                        donorStmt.close();
                    } catch (Exception e) {
                        log("Error fetching donor info or sending email", e);
                    }

                    try {
                        PreparedStatement dpStmt = conn.prepareStatement(
                                "SELECT email FROM delivery_partners WHERE status = 'Active'");
                        ResultSet dpRs = dpStmt.executeQuery();
                        while (dpRs.next()) {
                            String email = dpRs.getString("email");
                            String subject = "New Pickup Available";
                            String message = "A donation has been accepted by NGO: " + ngoUsername + ".\n\n" +
                                    "Visit your dashboard to accept the task:\n" +
                                    "http://yourdomain.com/deliveryDashboard.jsp";
                            EmailUtil.sendEmail(email, subject, message);
                        }
                        dpRs.close();
                        dpStmt.close();
                    } catch (Exception e) {
                        log("Error notifying delivery partners", e);
                    }

                    safeRedirect(response, "ngoDashboard.jsp");
                    return;

                } else {
                    session.setAttribute("msg", "error");
                    safeRedirect(response, "ngoDashboard.jsp");
                    return;
                }

            } else if ("Decline".equalsIgnoreCase(action)) {
                PreparedStatement declineStmt = conn.prepareStatement(
                        "UPDATE donations SET status = 'DECLINED' WHERE id = ?");
                declineStmt.setString(1, donationId);
                int rows = declineStmt.executeUpdate();
                declineStmt.close();

                session.setAttribute("msg", rows > 0 ? "declined" : "error");
                safeRedirect(response, "ngoDashboard.jsp");
                return;
            }

            safeRedirect(response, "ngoDashboard.jsp");

        } catch (Exception e) {
            log("Unhandled exception in AcceptDonationServlet", e);
            session.setAttribute("msg", "error");
            safeRedirect(response, "ngoDashboard.jsp");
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
