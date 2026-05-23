<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.leftovershare.model.DreamDrop" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<%
    DreamDrop dreamDrop = (DreamDrop) request.getAttribute("dreamDrop");
    if (dreamDrop == null) {
        response.sendRedirect("viewDreamDrops.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Edit DreamDrop</title>
    <meta charset="UTF-8">
    <style>
        /* Your existing styles */
        body {
            font-family: Arial, sans-serif;
            background: #f0f2f5;
            padding: 20px;
        }
        form {
            background-color: #fff;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 0 10px #ccc;
            max-width: 500px;
            margin: auto;
        }
        label {
            font-weight: bold;
            margin-top: 15px;
            display: block;
        }
        input[type="text"],
        input[type="number"],
        input[type="date"],
        textarea {
            width: 100%;
            padding: 10px;
            margin-top: 5px;
            border-radius: 5px;
            border: 1px solid #ccc;
            box-sizing: border-box;
        }
        input[type="submit"] {
            margin-top: 20px;
            padding: 10px 20px;
            background-color: #007bff;
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }
        input[type="submit"]:hover {
            background-color: #0056b3;
        }
    </style>
</head>
<body>

<h2>Edit DreamDrop</h2>

<form action="UpdateDreamDropServlet" method="post" id="editDreamDropForm">
    <input type="hidden" name="id" value="<%= dreamDrop.getId() %>" />

    <label for="foodItem">Food Item:</label>
    <textarea id="foodItem" name="foodItem" rows="4" required><%= dreamDrop.getFoodItem() %></textarea>

    <label for="quantity">Quantity:</label>
    <input type="number" id="quantity" name="quantity" min="1" value="<%= dreamDrop.getQuantity() %>" required />

    <label for="scheduledDate">Scheduled Date:</label>
    <input type="date" id="scheduledDate" name="scheduledDate" 
           value="<%= dreamDrop.getScheduledDate().toString() %>" required />

    <label for="location">Location:</label>
    <input type="text" id="location" name="location" value="<%= dreamDrop.getLocation() %>" required />

    <input type="submit" value="Update DreamDrop" />
</form>

<script>
document.addEventListener('DOMContentLoaded', () => {
    const editForm = document.getElementById('editDreamDropForm');
    editForm.addEventListener('submit', function (e) {
        const quantity = this.quantity.value;
        const date = this.scheduledDate.value;
        const today = new Date().toISOString().split('T')[0];

        if (!quantity || quantity <= 0) {
            alert("Please enter a valid quantity (greater than 0).");
            e.preventDefault();
            return;
        }

        if (!date || date < today) {
            alert("Please select a valid scheduled date (today or future).");
            e.preventDefault();
            return;
        }
    });
});
</script>

</body>
</html>
