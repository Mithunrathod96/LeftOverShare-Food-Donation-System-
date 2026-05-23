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
    ResultSet rs = stmt.executeQuery("SELECT * FROM users WHERE role != 'admin' ORDER BY id DESC");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Users - CareBites</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&family=Montserrat:wght@700;800;900&display=swap" rel="stylesheet">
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

        /* Sidebar Styles (Consistent) */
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

        /* Table Area */
        .table-section {
            background: var(--white);
            border-radius: 10px;
            padding: 2rem;
            box-shadow: var(--shadow);
        }

        table { width: 100%; border-collapse: collapse; margin-top: 1rem; }
        th, td { padding: 15px; text-align: left; border-bottom: 1px solid var(--gray-light); }
        th { background: rgba(46, 125, 50, 0.05); color: var(--primary-dark); font-weight: 600; }

        .role-badge {
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 500;
            text-transform: uppercase;
        }

        .role-user { background: #E3F2FD; color: #1976D2; }
        .role-ngo { background: #FFF3E0; color: #E65100; }
        .role-delivery { background: #F3E5F5; color: #7B1FA2; }

        .btn {
            padding: 6px 12px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 0.9rem;
            transition: var(--transition);
        }

        .btn-danger { background: var(--accent); color: white; }
        .btn-danger:hover { background: #d32f2f; transform: scale(1.05); }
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
                <a href="manageUsers.jsp" class="menu-item active"><i class="fas fa-users"></i><span>Manage Users</span></a>
                <a href="reports.jsp" class="menu-item"><i class="fas fa-chart-bar"></i><span>Reports</span></a>
                <a href="settings.jsp" class="menu-item"><i class="fas fa-cog"></i><span>Settings</span></a>
                <a href="Logout.jsp" class="menu-item"><i class="fas fa-sign-out-alt"></i><span>Logout</span></a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="main-content">
            <div class="header">
                <h1 class="header-title">Manage Users & NGOs</h1>
                <div class="user-info">
                    <div class="user-avatar"><%= admin != null ? admin.substring(0, 1).toUpperCase() : "A" %></div>
                    <div class="user-details"><div class="user-name"><%= admin %></div><div class="user-role">Administrator</div></div>
                </div>
            </div>

            <div class="table-section">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Username</th>
                            <th>Role</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% while(rs.next()) { 
                            int id = rs.getInt("id");
                            String uname = rs.getString("username");
                            String urole = rs.getString("role");
                            String roleClass = "role-" + urole.toLowerCase();
                        %>
                        <tr>
                            <td>#<%= id %></td>
                            <td><strong><%= uname %></strong></td>
                            <td><span class="role-badge <%= roleClass %>"><%= urole %></span></td>
                            <td><span style="color: #4CAF50;"><i class="fas fa-circle" style="font-size: 0.6rem; margin-right: 5px;"></i> Active</span></td>
                            <td>
                                <form action="ManageUserServlet" method="post" style="display:inline;">
                                    <input type="hidden" name="userId" value="<%= id %>">
                                    <button type="submit" name="action" value="Delete" class="btn btn-danger">
                                        <i class="fas fa-trash"></i> Delete
                                    </button>
                                </form>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>
<%
    rs.close();
    stmt.close();
    conn.close();
%>
