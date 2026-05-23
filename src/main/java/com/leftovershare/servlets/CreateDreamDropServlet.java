package com.leftovershare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.time.LocalDate;

import com.leftovershare.dao.DreamDropDAO;
import com.leftovershare.model.DreamDrop;
import com.leftovershare.utill.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/CreateDreamDropServlet")
public class CreateDreamDropServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String foodItem = request.getParameter("foodItem");
        String quantityStr = request.getParameter("quantity");
        String location = request.getParameter("location");
        String scheduledDateStr = request.getParameter("scheduledDate");

        if (foodItem == null || foodItem.trim().isEmpty() ||
            quantityStr == null || location == null || location.trim().isEmpty() ||
            scheduledDateStr == null || scheduledDateStr.trim().isEmpty()) {

            response.sendRedirect("userDashboard.jsp?error=Missing+required+fields");
            return;
        }

        int quantity;
        Date scheduledDate;

        try {
            quantity = Integer.parseInt(quantityStr);
            if (quantity <= 0) {
                response.sendRedirect("userDashboard.jsp?error=Quantity+must+be+positive");
                return;
            }

            scheduledDate = Date.valueOf(scheduledDateStr);
            if (scheduledDate.toLocalDate().isBefore(LocalDate.now())) {
                response.sendRedirect("userDashboard.jsp?error=Date+must+be+today+or+future");
                return;
            }

        } catch (Exception e) {
            response.sendRedirect("userDashboard.jsp?error=Invalid+input+values");
            return;
        }

        DreamDrop drop = new DreamDrop();
        drop.setUserId(userId);
        drop.setFoodItem(foodItem.trim());
        drop.setQuantity(quantity);
        drop.setLocation(location.trim());
        drop.setScheduledDate(scheduledDate);

        try (Connection con = DBUtil.getConnection()) {
            DreamDropDAO dao = new DreamDropDAO(con);
            dao.createDreamDrop(drop);
            response.sendRedirect("userDashboard.jsp?msg=DreamDrop+Created+Successfully");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("userDashboard.jsp?error=Failed+to+create+DreamDrop");
        }
    }
}
