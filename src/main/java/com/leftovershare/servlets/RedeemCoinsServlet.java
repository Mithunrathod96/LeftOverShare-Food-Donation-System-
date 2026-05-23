package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.leftovershare.utill.DBUtil;
import com.leftovershare.utill.EmailUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/RedeemCoinsServlet")
public class RedeemCoinsServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String deliveryUsername = (session != null) ? (String) session.getAttribute("deliveryUsername") : null;

        // Get form inputs
        int coinsToRedeem = Integer.parseInt(request.getParameter("coinsToRedeem"));
        String accountHolder = request.getParameter("accountHolder");
        String accountNumber = request.getParameter("accountNumber");
        String ifscCode = request.getParameter("ifscCode");

        try (Connection conn = DBUtil.getConnection()) {
            PreparedStatement checkStmt = conn.prepareStatement(
                "SELECT coins_balance, email FROM delivery_partners WHERE username = ?");
            checkStmt.setString(1, deliveryUsername);
            ResultSet rs = checkStmt.executeQuery();

            if (rs.next()) {
                int currentBalance = rs.getInt("coins_balance");
                String email = rs.getString("email");

                if (coinsToRedeem <= 0) {
                    session.setAttribute("msg", "Invalid coin amount.");
                } else if (currentBalance >= coinsToRedeem) {
                    // Deduct coins and update bank details
                    PreparedStatement updateStmt = conn.prepareStatement(
                        "UPDATE delivery_partners SET coins_balance = coins_balance - ?, " +
                        "account_holder_name = ?, bank_account = ?, ifsc_code = ? WHERE username = ?");
                    updateStmt.setInt(1, coinsToRedeem);
                    updateStmt.setString(2, accountHolder);
                    updateStmt.setString(3, accountNumber);
                    updateStmt.setString(4, ifscCode);
                    updateStmt.setString(5, deliveryUsername);
                    updateStmt.executeUpdate();

                    int newBalance = currentBalance - coinsToRedeem;
                    session.setAttribute("coinsBalance", newBalance);

                    // Send email notification
                    if (email != null && !email.trim().isEmpty()) {
                        String subject = "Coin Redemption Successful";
                        String body = "Hello " + deliveryUsername + ",\n\n" +
                                      "You have successfully redeemed " + coinsToRedeem + " coins.\n" +
                                      "Equivalent Amount: ₹" + coinsToRedeem + "\n" +
                                      "Remaining Balance: " + newBalance + " coins.\n\n" +
                                      "The amount will be credited to your bank account ending in " +
                                      accountNumber.substring(accountNumber.length() - 4) + ".\n\n" +
                                      "Thank you for your service!\n" +
                                      "— LeftoverShare Team";
                        EmailUtil.sendEmail(email, subject, body);
                    }

                    session.setAttribute("msg", "You have redeemed " + coinsToRedeem +
                        " coins. Remaining balance: " + newBalance + " coins. Email confirmation sent.");
                } else {
                    session.setAttribute("msg", "You cannot redeem more coins than your balance.");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("msg", "Redemption failed due to an error.");
        }

        response.sendRedirect("deliveryDashboard.jsp");
    }
}
