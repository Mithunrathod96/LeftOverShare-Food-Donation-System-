package com.leftovershare.servlets;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;

import com.leftovershare.dao.DreamDropDAO;
import com.leftovershare.utill.DBUtil;

@WebServlet("/ClaimDreamDropServlet")
public class ClaimDreamDropServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null || session.getAttribute("role") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int ngoId = (Integer) session.getAttribute("userId");
        String role = (String) session.getAttribute("role");

        if (!"ngo".equalsIgnoreCase(role)) {
            response.sendRedirect("login.jsp");
            return;
        }

        int dropId = Integer.parseInt(request.getParameter("dropId"));

        try {
            Connection con = DBUtil.getConnection();
            DreamDropDAO dao = new DreamDropDAO(con);
            dao.claimDreamDrop(dropId, ngoId);
            response.sendRedirect("ngoDashboard.jsp?msg=DreamDrop+Claimed");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("viewDreamDrops.jsp?error=Failed+to+claim+drop");
        }
    }
}
