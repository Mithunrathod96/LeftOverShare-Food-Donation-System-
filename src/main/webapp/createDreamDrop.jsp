<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.time.LocalDate" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Create DreamDrop</title>
    <style>
        /* Your existing styles */
        body {
            font-family: Arial, sans-serif;
            background: #f4f4f4;
            padding: 20px;
        }
        h2 {
            color: #333;
        }
        form {
            background-color: #fff;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0px 0px 10px #ccc;
            max-width: 500px;
            margin: auto;
        }
        label {
            font-weight: bold;
            display: block;
            margin-top: 15px;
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
            background-color: #28a745;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }
        input[type="submit"]:hover {
            background-color: #218838;
        }
    </style>
</head>
<body>

<h2>Create a DreamDrop</h2>

<form id="createDreamDropForm" action="CreateDreamDropServlet" method="post">
    <label for="foodItem">Food Description:</label>
    <textarea id="foodItem" name="foodItem" rows="4" cols="50" required></textarea>

    <label for="quantity">Quantity (plates/units):</label>
    <input type="number" id="quantity" name="quantity" min="1" required />

    <label for="scheduledDate">Date When Food Will Be Available:</label>
    <input type="date" id="scheduledDate" name="scheduledDate" required 
           min="<%= LocalDate.now() %>" />

    <label for="location">Pickup Location:</label>
    <input type="text" id="location" name="location" required />

    <input type="submit" value="Create DreamDrop" />
</form>

<script>
document.addEventListener('DOMContentLoaded', () => {
    const createForm = document.getElementById('createDreamDropForm');
    createForm.addEventListener('submit', function (e) {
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
