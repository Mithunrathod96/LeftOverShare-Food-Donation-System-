<%@ page session="true" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<%
    session.invalidate();
    response.sendRedirect("index.jsp");
%>
