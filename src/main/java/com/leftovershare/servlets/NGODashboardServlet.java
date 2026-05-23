package com.leftovershare.servlets;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import com.leftovershare.dao.DonationDAO;
import com.leftovershare.dao.DreamDropDAO;
import com.leftovershare.model.Donation;
import com.leftovershare.model.DreamDrop;
import com.leftovershare.utill.DBUtil;

@WebServlet("/NGODashboardServlet")
public class NGODashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L; // recommended for Serializable classes

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try (Connection con = DBUtil.getConnection()) {
            DonationDAO donationDAO = new DonationDAO(con);
            DreamDropDAO dreamDropDAO = new DreamDropDAO(con);

            List<Donation> donations = donationDAO.getAvailableDonationsForNGO();
            List<DreamDrop> dreamDrops = dreamDropDAO.getAvailableDreamDropsForNGO();

            request.setAttribute("donations", donations);
            request.setAttribute("dreamDrops", dreamDrops);

            request.getRequestDispatcher("ngoDashboard.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            // Set error attribute for JSP (if needed)
            request.setAttribute("error", "Database connection error: " + e.getMessage());
            // Instead of throwing away request, send error properly
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Unable to load NGO Dashboard.");
        }
    }
}
