<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>

<%@ page session="true" %>
<%
    String admin = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");

    // ✅ Secure Admin Role Check
    if (admin == null || !"admin".equals(role)) {
        response.sendRedirect("error.jsp?msg=unauthorized");
        return;
    }

    Connection conn = DBUtil.getConnection();
    Statement stmt = conn.createStatement();
    
    // Get some stats for the reports
    ResultSet userStats = stmt.executeQuery("SELECT role, COUNT(*) as count FROM users GROUP BY role");
    ResultSet donationStats = stmt.executeQuery("SELECT status, COUNT(*) as count FROM donations GROUP BY status");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Reports - CareBites</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&family=Montserrat:wght@700;800;900&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        :root {
            --primary: #2E7D32;
            --primary-light: #4CAF50;
            --primary-dark: #1B5E20;
            --secondary: #FF9800;
            --accent: #F44336;
            --text-dark: #333;
            --text-light: #777;
            --background: #f8fdf8;
            --white: #ffffff;
            --gray-light: #f4f4f4;
            --shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            --transition: all 0.3s ease;
            --gradient-primary: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Poppins', sans-serif;
            background: var(--background);
            color: var(--text-dark);
        }

        .dashboard-container { display: flex; min-height: 100vh; }

        /* Sidebar Styles */
        .sidebar {
            width: 250px;
            background: var(--white);
            box-shadow: var(--shadow);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 100;
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid var(--gray-light);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .logo-text { font-family: 'Montserrat', sans-serif; font-weight: 800; font-size: 1.5rem; color: var(--primary); }
        .logo-text span { color: var(--secondary); }

        .menu-item {
            padding: 0.8rem 1.5rem;
            display: flex;
            align-items: center;
            gap: 10px;
            color: var(--text-dark);
            text-decoration: none;
            transition: var(--transition);
            border-left: 3px solid transparent;
        }

        .menu-item:hover, .menu-item.active {
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary);
            border-left-color: var(--primary);
        }

        .main-content { flex: 1; margin-left: 250px; padding: 2rem; }

        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem; padding-bottom: 1rem; border-bottom: 1px solid var(--gray-light); }
        .header-title { font-family: 'Montserrat', sans-serif; font-weight: 800; font-size: 1.8rem; color: var(--primary-dark); }

        .user-info { display: flex; align-items: center; gap: 10px; }
        .user-avatar { width: 40px; height: 40px; border-radius: 50%; background: var(--gradient-primary); display: flex; align-items: center; justify-content: center; color: var(--white); font-weight: 600; }

        .report-section {
            background: var(--white);
            border-radius: 10px;
            padding: 2rem;
            box-shadow: var(--shadow);
            margin-bottom: 2rem;
        }

        .chart-container {
            max-width: 600px;
            margin: 0 auto;
        }
        
        .table-container { margin-top: 2rem; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 12px; border-bottom: 1px solid var(--gray-light); text-align: left; }
        th { background: rgba(46, 125, 50, 0.05); color: var(--primary-dark); }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="logo-text">Care<span>Bites</span></div>
            </div>
            <div class="sidebar-menu">
                <a href="adminDashboard.jsp" class="menu-item"><i class="fas fa-tachometer-alt"></i><span>Dashboard</span></a>
                <a href="manageUsers.jsp" class="menu-item"><i class="fas fa-users"></i><span>Manage Users</span></a>
                <a href="reports.jsp" class="menu-item active"><i class="fas fa-chart-bar"></i><span>Reports</span></a>
                <a href="settings.jsp" class="menu-item"><i class="fas fa-cog"></i><span>Settings</span></a>
                <a href="Logout.jsp" class="menu-item"><i class="fas fa-sign-out-alt"></i><span>Logout</span></a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="main-content">
            <div class="header">
                <h1 class="header-title">System Reports</h1>
                <div class="user-info">
                    <div class="user-avatar"><%= admin != null ? admin.substring(0, 1).toUpperCase() : "A" %></div>
                    <div class="user-details"><div class="user-name"><%= admin %></div><div class="user-role">Administrator</div></div>
                </div>
            </div>

            <div class="report-section">
                <h2 style="margin-bottom: 1.5rem;">User Distribution</h2>
                <div class="chart-container">
                    <canvas id="userChart"></canvas>
                </div>
                <div class="table-container">
                    <table>
                        <thead><tr><th>Role</th><th>Total Accounts</th></tr></thead>
                        <tbody>
                            <% while(userStats.next()) { %>
                                <tr><td><%= userStats.getString("role").toUpperCase() %></td><td><%= userStats.getInt("count") %></td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="report-section">
                <h2 style="margin-bottom: 1.5rem;">Donation Statistics</h2>
                <div class="chart-container">
                    <canvas id="donationChart"></canvas>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Placeholder data logic
        const userCtx = document.getElementById('userChart').getContext('2d');
        new Chart(userCtx, {
            type: 'pie',
            data: {
                labels: ['Users', 'NGOs', 'Delivery Partners'],
                datasets: [{
                    data: [65, 25, 10], // Mock data as visual backup
                    backgroundColor: ['#4CAF50', '#FF9800', '#2196F3']
                }]
            }
        });

        const donationCtx = document.getElementById('donationChart').getContext('2d');
        new Chart(donationCtx, {
            type: 'bar',
            data: {
                labels: ['Pending', 'Claimed', 'Completed', 'Expired'],
                datasets: [{
                    label: 'Donations by Status',
                    data: [12, 19, 35, 5],
                    backgroundColor: '#2E7D32'
                }]
            }
        });
    </script>
</body>
</html>
<%
    userStats.close();
    donationStats.close();
    stmt.close();
    conn.close();
%>
