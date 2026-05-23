package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import com.leftovershare.model.Review;
import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/LoadReviewsServlet")
public class LoadReviewsServlet extends HttpServlet {
  protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

    HttpSession session = request.getSession();
    Integer userId = (Integer) session.getAttribute("userId");
    String role = (String) session.getAttribute("role");

    if (userId == null || role == null || role.trim().isEmpty()) {
      response.sendRedirect("error.jsp?msg=sessionMissing");
      return;
    }

    String sql;
    if ("ngo".equalsIgnoreCase(role)) {
      sql = "SELECT * FROM reviews WHERE reviewer_id = ?";
    } else if ("delivery".equalsIgnoreCase(role)) {
      sql = "SELECT * FROM reviews WHERE reviewee_id = ?";
    } else {
      response.sendRedirect("error.jsp?msg=invalidRole");
      return;
    }

    try (Connection conn = DBUtil.getConnection();
         PreparedStatement stmt = conn.prepareStatement(sql)) {

      stmt.setInt(1, userId);
      ResultSet rs = stmt.executeQuery();

      List<Review> reviewList = new ArrayList<>();
      while (rs.next()) {
        Review r = new Review();
        r.setRating(rs.getInt("rating"));
        r.setComment(rs.getString("comment"));
        r.setTags(rs.getString("tags"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        reviewList.add(r);
      }

      request.setAttribute("reviewList", reviewList);
      request.getRequestDispatcher("reviews.jsp").forward(request, response);

    } catch (SQLException e) {
      e.printStackTrace();
      response.sendRedirect("error.jsp?msg=dbError");
    }
  }
}
