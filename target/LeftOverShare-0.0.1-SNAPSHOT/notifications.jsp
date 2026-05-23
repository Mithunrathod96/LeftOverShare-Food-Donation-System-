<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.leftovershare.model.Notification" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>My Notifications</title>
    <link rel="stylesheet" 
          href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
</head>
<body class="container mt-5">

    <h2>🔔 My Notifications</h2>
    <hr>

    <%
        List<Notification> notifications = (List<Notification>) request.getAttribute("notifications");
        if (notifications != null && !notifications.isEmpty()) {
    %>
        <ul class="list-group">
            <% for (Notification n : notifications) { %>
                <li class="list-group-item">
                    <strong><%= n.getTitle() %></strong><br>
                    <%= n.getMessage() %><br>
                    <small class="text-muted"><%= n.getCreatedAt() %></small>
                </li>
            <% } %>
        </ul>
    <%
        } else {
    %>
        <p class="text-muted">No new notifications 🎉</p>
    <%
        }
    %>

    <a href="<%= request.getContextPath() %>/userDashboard.jsp" 
   class="btn btn-success mt-3">⬅ Back to Dashboard</a>
    
</body>
</html>
