package com.leftovershare.servlets;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;

import com.leftovershare.dao.DreamDropDAO;
import com.leftovershare.utill.DBUtil;

@WebServlet("/ConfirmDreamDropServlet")
public class ConfirmDreamDropServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int dropId = Integer.parseInt(request.getParameter("dropId"));

        try {
            Connection con = DBUtil.getConnection();
            DreamDropDAO dao = new DreamDropDAO(con);
            dao.confirmDreamDrop(dropId);
            response.sendRedirect("userDashboard.jsp?msg=DreamDrop+Confirmed");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("userDashboard.jsp?error=Failed+to+confirm+drop");
        }
    }
}
