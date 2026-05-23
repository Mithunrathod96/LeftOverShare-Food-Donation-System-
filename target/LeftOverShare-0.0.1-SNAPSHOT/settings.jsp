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
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Settings - CareBites</title>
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
            --gradient-secondary: linear-gradient(135deg, var(--secondary) 0%, #FFB74D 100%);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background: var(--background);
            color: var(--text-dark);
            line-height: 1.6;
        }

        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar Styles (Consistent with adminDashboard.jsp) */
        .sidebar {
            width: 250px;
            background: var(--white);
            box-shadow: var(--shadow);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 100;
            transition: var(--transition);
        }

        .sidebar-header {
            padding: 1.5rem;
            border-bottom: 1px solid var(--gray-light);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .logo-icon {
            font-size: 2rem;
            color: var(--primary);
        }

        .logo-text {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 1.5rem;
            color: var(--primary);
        }

        .logo-text span {
            color: var(--secondary);
        }

        .sidebar-menu {
            padding: 1rem 0;
        }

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

        .menu-item:hover {
            background: rgba(46, 125, 50, 0.1);
            color: var(--primary);
            border-left-color: var(--primary);
        }

        .menu-item.active {
            background: rgba(46, 125, 50, 0.15);
            color: var(--primary);
            border-left-color: var(--primary);
            font-weight: 500;
        }

        .menu-item i {
            width: 20px;
            text-align: center;
        }

        /* Main Content Styles */
        .main-content {
            flex: 1;
            margin-left: 250px;
            padding: 2rem;
            transition: var(--transition);
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--gray-light);
        }

        .header-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 1.8rem;
            color: var(--primary-dark);
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--gradient-primary);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--white);
            font-weight: 600;
        }

        .user-details {
            display: flex;
            flex-direction: column;
        }

        .user-name {
            font-weight: 600;
            color: var(--primary-dark);
        }

        .user-role {
            font-size: 0.8rem;
            color: var(--text-light);
            text-transform: uppercase;
        }

        /* Settings Content */
        .settings-card {
            background: var(--white);
            border-radius: 10px;
            padding: 2rem;
            box-shadow: var(--shadow);
            margin-bottom: 2rem;
        }

        .settings-section-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.3rem;
            margin-bottom: 1.5rem;
            color: var(--primary-dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 500;
        }

        .form-control {
            width: 100%;
            padding: 0.8rem;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-family: inherit;
        }

        .btn {
            padding: 0.8rem 1.5rem;
            border-radius: 50px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn-primary {
            background: var(--gradient-primary);
            color: var(--white);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(46, 125, 50, 0.3);
        }

        /* Responsive */
        @media (max-width: 992px) {
            .sidebar { width: 70px; }
            .sidebar-header .logo-text, .menu-item span { display: none; }
            .main-content { margin-left: 70px; }
            .menu-item { justify-content: center; padding: 1rem; }
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="logo-icon">
                    <svg width="30" height="30" viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg">
                        <path d="M50 90 C 20 65, 5 45, 10 25 C 15 5, 40 10, 50 30 Z" fill="#FFA726"/>
                        <path d="M50 90 C 80 65, 95 45, 90 25 C 85 5, 60 10, 50 30 Z" fill="#EF5350"/>
                        <path d="M50 30 C 50 15, 65 10, 65 20 C 65 30, 50 30, 50 30 Z" fill="#4CAF50"/>
                    </svg>
                </div>
                <div class="logo-text">Care<span>Bites</span></div>
            </div>
            
            <div class="sidebar-menu">
                <a href="adminDashboard.jsp" class="menu-item">
                    <i class="fas fa-tachometer-alt"></i>
                    <span>Dashboard</span>
                </a>
                <a href="manageUsers.jsp" class="menu-item">
                    <i class="fas fa-users"></i>
                    <span>Manage Users</span>
                </a>
                <a href="reports.jsp" class="menu-item">
                    <i class="fas fa-chart-bar"></i>
                    <span>Reports</span>
                </a>
                <a href="settings.jsp" class="menu-item active">
                    <i class="fas fa-cog"></i>
                    <span>Settings</span>
                </a>
                <a href="Logout.jsp" class="menu-item">
                    <i class="fas fa-sign-out-alt"></i>
                    <span>Logout</span>
                </a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="main-content">
            <div class="header">
                <h1 class="header-title">Admin Settings</h1>
                <div class="user-info">
                    <div class="user-avatar">
                        <%= admin != null ? admin.substring(0, 1).toUpperCase() : "A" %>
                    </div>
                    <div class="user-details">
                        <div class="user-name"><%= admin %></div>
                        <div class="user-role">Administrator</div>
                    </div>
                </div>
            </div>

            <div class="settings-card animated">
                <h2 class="settings-section-title">
                    <i class="fas fa-user-circle"></i> Profile Settings
                </h2>
                <div class="form-group">
                    <label class="form-label">Admin Username</label>
                    <input type="text" class="form-control" value="<%= admin %>" readonly>
                </div>
                <div class="form-group">
                    <label class="form-label">Email Address</label>
                    <input type="email" class="form-control" value="admin@carebites.com">
                </div>
                <button class="btn btn-primary">
                    <i class="fas fa-save"></i> Update Profile
                </button>
            </div>

            <div class="settings-card animated delay-1">
                <h2 class="settings-section-title">
                    <i class="fas fa-shield-alt"></i> Security
                </h2>
                <div class="form-group">
                    <label class="form-label">Current Password</label>
                    <input type="password" class="form-control" placeholder="••••••••">
                </div>
                <div class="form-group">
                    <label class="form-label">New Password</label>
                    <input type="password" class="form-control" placeholder="New Password">
                </div>
                <button class="btn btn-primary">
                    <i class="fas fa-key"></i> Change Password
                </button>
            </div>
            
            <div class="settings-card animated delay-2" style="border-top: 4px solid var(--accent);">
                <h2 class="settings-section-title" style="color: var(--accent);">
                    <i class="fas fa-exclamation-triangle"></i> Danger Zone
                </h2>
                <p style="color: var(--text-light); margin-bottom: 1.5rem;">These actions are irreversible. Please proceed with caution.</p>
                <button class="btn" style="background: var(--accent); color: white;">
                    <i class="fas fa-trash"></i> Reset All Data
                </button>
            </div>
        </div>
    </div>
</body>
</html>
