package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.*;

import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/submitReview")
public class SubmitReviewServlet extends HttpServlet {
  protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

    request.setCharacterEncoding("UTF-8");
    response.setContentType("text/plain;charset=UTF-8");

    String donationIdStr = request.getParameter("donationId");
    String reviewerIdStr = request.getParameter("reviewerId");
    String revieweeIdStr = request.getParameter("revieweeId");
    String ratingStr = request.getParameter("rating");
    String comment = request.getParameter("comment");
    String[] tagArray = request.getParameterValues("tags");
    String tags = (tagArray != null) ? String.join(",", tagArray) : "";

    if (donationIdStr == null || reviewerIdStr == null || revieweeIdStr == null || ratingStr == null ||
        donationIdStr.trim().isEmpty() || reviewerIdStr.trim().isEmpty() ||
        revieweeIdStr.trim().isEmpty() || ratingStr.trim().isEmpty()) {
      response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
      response.getWriter().write("Missing or invalid parameters");
      System.out.println("donationId = " + donationIdStr);
      System.out.println("reviewerId = " + reviewerIdStr);
      System.out.println("revieweeId = " + revieweeIdStr);
      System.out.println("rating = " + ratingStr);
      return;
    }

    int donationId, reviewerId, revieweeId, rating;
    try {
      donationId = Integer.parseInt(donationIdStr);
      reviewerId = Integer.parseInt(reviewerIdStr);
      revieweeId = Integer.parseInt(revieweeIdStr);
      rating = Integer.parseInt(ratingStr);
    } catch (NumberFormatException e) {
      response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
      response.getWriter().write("Invalid numeric input");
      return;
    }

    if (rating < 1 || rating > 5) {
      response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
      response.getWriter().write("Rating must be between 1 and 5");
      return;
    }

    try (Connection conn = DBUtil.getConnection()) {

      // 🔍 Check for duplicate review
      try (PreparedStatement check = conn.prepareStatement(
          "SELECT COUNT(*) FROM reviews WHERE donation_id = ? AND reviewer_id = ?")) {
        check.setInt(1, donationId);
        check.setInt(2, reviewerId);
        try (ResultSet rs = check.executeQuery()) {
          if (rs.next() && rs.getInt(1) > 0) {
            response.setStatus(HttpServletResponse.SC_CONFLICT);
            response.getWriter().write("Review already submitted for this donation.");
            return;
          }
        }
      }

      // ✅ Insert review
      try (PreparedStatement stmt = conn.prepareStatement(
          "INSERT INTO reviews (donation_id, reviewer_id, reviewee_id, rating, comment, tags) VALUES (?, ?, ?, ?, ?, ?)")) {
        stmt.setInt(1, donationId);
        stmt.setInt(2, reviewerId);
        stmt.setInt(3, revieweeId);
        stmt.setInt(4, rating);
        stmt.setString(5, comment);
        stmt.setString(6, tags);
        int rowsInserted = stmt.executeUpdate();
        System.out.println("Review inserted: " + rowsInserted);
      }

      // ✅ Mark donation as reviewed
      try (PreparedStatement updateFlag = conn.prepareStatement(
          "UPDATE donations SET review_submitted = TRUE WHERE id = ?")) {
        updateFlag.setInt(1, donationId);
        updateFlag.executeUpdate();
      }

      // ✅ Success response
      response.setStatus(HttpServletResponse.SC_OK);
      response.getWriter().write("Review submitted successfully");

      // Optional: redirect to thank-you page
      // response.sendRedirect("thankYou.jsp?msg=reviewSuccess");

    } catch (SQLException e) {
      e.printStackTrace(); // Log full stack trace
      response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
      response.getWriter().write("Error saving review: " + e.getMessage());
    }
  }
}
