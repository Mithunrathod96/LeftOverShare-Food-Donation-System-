<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Donation Success</title>
    <script>
        // Show popup and redirect after 3 seconds
        window.onload = function() {
            alert("Donated Successfully!");
            setTimeout(function() {
                window.location.href = "index.jsp";
            }, 3000); // 3 seconds
        };
    </script>
</head>
<body>
    <h2>Thank you for your donation!</h2>
</body>
</html>
