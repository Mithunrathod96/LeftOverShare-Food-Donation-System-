<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*,com.leftovershare.utill.DBUtil" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    String deliveryUsername = (String) session.getAttribute("deliveryUsername");
    String ngoName = (String) session.getAttribute("username");
    
    if (deliveryUsername == null) {
        response.sendRedirect("deliveryLogin.jsp");
        return;
    }
    
    // Initialize default values for session attributes if not present
    if (session.getAttribute("coinsBalance") == null) {
        session.setAttribute("coinsBalance", 0);
    }
    if (session.getAttribute("trustScore") == null) {
        session.setAttribute("trustScore", 75);
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delivery Dashboard | CareBites</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #4CAF50;
            --primary-dark: #388E3C;
            --primary-light: #E8F5E9;
            --secondary: #2196F3;
            --accent: #FF9800;
            --light: #f8f9fa;
            --dark: #343a40;
            --gray: #6c757d;
            --success: #28a745;
            --danger: #dc3545;
            --warning: #ffc107;
            --border-radius: 12px;
            --box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            --transition: all 0.3s ease;
            --gradient-primary: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            --gradient-secondary: linear-gradient(135deg, var(--secondary) 0%, #64B5F6 100%);
            --gradient-accent: linear-gradient(135deg, var(--accent) 0%, #FFB74D 100%);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e8f5e9 100%);
            color: #333;
            line-height: 1.6;
            min-height: 100vh;
        }

        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar Styles */
        .sidebar {
            width: 280px;
            background: var(--primary-dark);
            color: white;
            padding: 2rem 1.5rem;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 100;
            transition: var(--transition);
        }

        .sidebar-header {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .logo-icon {
            font-size: 2rem;
        }

        .logo-text {
            font-size: 1.5rem;
            font-weight: 700;
        }

        .logo-text span {
            color: var(--accent);
        }

        .sidebar-menu {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        .menu-item {
            padding: 0.8rem 1rem;
            border-radius: var(--border-radius);
            display: flex;
            align-items: center;
            gap: 10px;
            transition: var(--transition);
            color: rgba(255, 255, 255, 0.8);
            text-decoration: none;
        }

        .menu-item:hover, .menu-item.active {
            background: rgba(255, 255, 255, 0.1);
            color: white;
        }

        .menu-item i {
            width: 20px;
            text-align: center;
        }

        /* Main Content Styles */
        .main-content {
            flex: 1;
            margin-left: 280px;
            padding: 2rem;
            transition: var(--transition);
        }

        /* Header Styles */
        .dashboard-header {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.5rem 2rem;
            margin-bottom: 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .welcome-section {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .user-avatar {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: var(--gradient-primary);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            font-weight: 600;
            color: white;
        }

        .welcome-text {
            display: flex;
            flex-direction: column;
        }

        .welcome-text h1 {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-dark);
        }

        .welcome-text p {
            color: var(--gray);
        }

        .user-actions {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .btn {
            padding: 0.6rem 1.2rem;
            border-radius: 50px;
            font-weight: 500;
            text-decoration: none;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            border: none;
            cursor: pointer;
        }

        .btn-primary {
            background: var(--gradient-primary);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(76, 175, 80, 0.3);
        }

        .btn-secondary {
            background: var(--secondary);
            color: white;
        }

        .btn-secondary:hover {
            background: #1976D2;
            transform: translateY(-2px);
        }

        .btn-accent {
            background: var(--gradient-accent);
            color: white;
        }

        .btn-accent:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(255, 152, 0, 0.3);
        }

        .btn-danger {
            background: var(--danger);
            color: white;
        }

        .btn-danger:hover {
            background: #c82333;
            transform: translateY(-2px);
        }

        /* Stats Section */
        .stats-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.5rem;
            display: flex;
            align-items: center;
            gap: 1rem;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.1);
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
        }

        .stat-icon.tasks {
            background: var(--gradient-primary);
        }

        .stat-icon.meals {
            background: var(--gradient-accent);
        }

        .stat-icon.co2 {
            background: var(--gradient-secondary);
        }

        .stat-icon.rating {
            background: linear-gradient(135deg, #9C27B0, #E91E63);
        }

        .stat-info {
            flex: 1;
        }

        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-dark);
            line-height: 1;
        }

        .stat-label {
            color: var(--gray);
            font-size: 0.9rem;
        }

        /* Trust Score & Badges Section */
        .trust-section {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.5rem 2rem;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 2rem;
            flex-wrap: wrap;
        }

        .trust-score {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .score-circle {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background: conic-gradient(var(--primary) ${sessionScope.trustScore}%, #e0e0e0 0%);
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
        }

        .score-circle::before {
            content: '';
            position: absolute;
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: white;
        }

        .score-value {
            position: relative;
            z-index: 1;
            font-weight: 700;
            font-size: 1.2rem;
            color: var(--primary-dark);
        }

        .score-text {
            display: flex;
            flex-direction: column;
        }

        .score-text h3 {
            font-size: 1.2rem;
            margin-bottom: 0.5rem;
        }

        .badges-container {
            display: flex;
            align-items: center;
            gap: 1rem;
            flex: 1;
        }

        .badge {
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-weight: 600;
            color: white;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            animation: popIn 0.6s ease-out;
        }

        .badge.gold {
            background: linear-gradient(135deg, #FFD700, #FFA000);
            box-shadow: 0 4px 10px rgba(255, 215, 0, 0.3);
        }

        .badge.silver {
            background: linear-gradient(135deg, #C0C0C0, #A0A0A0);
            box-shadow: 0 4px 10px rgba(192, 192, 192, 0.3);
        }

        .badge.bronze {
            background: linear-gradient(135deg, #CD7F32, #A0522D);
            box-shadow: 0 4px 10px rgba(205, 127, 50, 0.3);
        }

        @keyframes popIn {
            0% { transform: scale(0.5); opacity: 0; }
            100% { transform: scale(1); opacity: 1; }
        }

        /* Coins Balance Section */
        .coins-section {
            background: linear-gradient(135deg, #FFD700, #FFA000);
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.5rem 2rem;
            margin-bottom: 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            color: white;
        }

        .coins-info {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .coins-icon {
            font-size: 2.5rem;
        }

        .coins-text h3 {
            font-size: 1.2rem;
            margin-bottom: 0.5rem;
        }

        .coins-value {
            font-size: 2rem;
            font-weight: 700;
        }

        /* Tasks Section */
        .tasks-section {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            margin-bottom: 2rem;
        }

        .section-header {
            background: var(--gradient-primary);
            color: white;
            padding: 1.5rem 2rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .section-header h2 {
            font-size: 1.5rem;
            font-weight: 600;
            margin: 0;
        }

        .table-container {
            overflow-x: auto;
        }

        .tasks-table {
            width: 100%;
            border-collapse: collapse;
        }

        .tasks-table th {
            background-color: var(--primary-light);
            color: var(--primary-dark);
            font-weight: 600;
            text-align: left;
            padding: 1rem;
            border-bottom: 2px solid var(--primary);
        }

        .tasks-table td {
            padding: 1rem;
            border-bottom: 1px solid #eee;
            vertical-align: middle;
        }

        .tasks-table tr:hover {
            background-color: rgba(76, 175, 80, 0.05);
        }

        .task-id {
            font-weight: 600;
            color: var(--primary-dark);
        }

        .task-food {
            font-weight: 500;
        }

        .task-donor, .task-ngo {
            color: var(--gray);
        }

        .task-action {
            text-align: center;
        }

        .empty-state {
            text-align: center;
            padding: 3rem;
            color: var(--gray);
        }

        .empty-state i {
            font-size: 3rem;
            margin-bottom: 1rem;
            color: #ddd;
        }

        .empty-state p {
            font-size: 1.1rem;
            margin-bottom: 0.5rem;
        }

        /* Chat Section */
        .chat-section {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            margin-bottom: 2rem;
        }

        .chat-table {
            width: 100%;
            border-collapse: collapse;
        }

        .chat-table th {
            background-color: var(--primary-light);
            color: var(--primary-dark);
            font-weight: 600;
            text-align: left;
            padding: 1rem;
            border-bottom: 2px solid var(--primary);
        }

        .chat-table td {
            padding: 1rem;
            border-bottom: 1px solid #eee;
            vertical-align: middle;
        }

        .chat-table tr:hover {
            background-color: rgba(76, 175, 80, 0.05);
        }

        /* Footer */
        .dashboard-footer {
            text-align: center;
            color: var(--gray);
            margin-top: 3rem;
            padding-top: 1.5rem;
            border-top: 1px solid #ddd;
        }

        /* Message Alert */
        .message-alert {
            padding: 1rem;
            border-radius: var(--border-radius);
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .message-alert.success {
            background: rgba(40, 167, 69, 0.1);
            color: var(--success);
            border-left: 4px solid var(--success);
        }

        /* Loading animation */
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid rgba(255,255,255,.3);
            border-radius: 50%;
            border-top-color: #fff;
            animation: spin 1s ease-in-out infinite;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* Responsive Design */
        @media (max-width: 992px) {
            .sidebar {
                width: 70px;
                padding: 1rem 0.5rem;
            }
            
            .sidebar-header .logo-text,
            .menu-item span {
                display: none;
            }
            
            .main-content {
                margin-left: 70px;
            }
            
            .menu-item {
                justify-content: center;
                padding: 1rem 0.5rem;
            }
            
            .trust-section {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
        }

        @media (max-width: 768px) {
            .stats-section {
                grid-template-columns: 1fr;
            }
            
            .dashboard-header {
                flex-direction: column;
                text-align: center;
            }
            
            .welcome-section {
                flex-direction: column;
                text-align: center;
            }
            
            .user-actions {
                justify-content: center;
                width: 100%;
            }
            
            .coins-section {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
            }
        }

        @media (max-width: 576px) {
            .main-content {
                padding: 1rem;
            }
            
            .section-header {
                padding: 1rem;
            }
            
            .tasks-table, .chat-table {
                font-size: 0.9rem;
            }
            
            .btn {
                padding: 0.5rem 1rem;
                font-size: 0.9rem;
            }
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="logo-icon">
                    <svg width="40" height="40" viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg">
                        <path d="M50 90 C 20 65, 5 45, 10 25 C 15 5, 40 10, 50 30 Z" fill="#FFA726"/>
                        <path d="M50 90 C 80 65, 95 45, 90 25 C 85 5, 60 10, 50 30 Z" fill="#EF5350"/>
                        <path d="M50 30 C 50 15, 65 10, 65 20 C 65 30, 50 30, 50 30 Z" fill="#4CAF50"/>
                        <circle cx="25" cy="40" r="3" fill="#E65100" opacity="0.3"/>
                        <circle cx="35" cy="55" r="2" fill="#E65100" opacity="0.3"/>
                        <circle cx="20" cy="55" r="2.5" fill="#E65100" opacity="0.3"/>
                        <path d="M75 30 C 80 35, 80 45, 75 50" stroke="white" stroke-width="3" stroke-linecap="round" fill="none" opacity="0.6"/>
                    </svg>
                </div>
                <div class="logo-text">Care<span>Bites</span></div>
            </div>
            
            <div class="sidebar-menu">
                <a href="#" class="menu-item active">
                    <i class="fas fa-tachometer-alt"></i>
                    <span>Dashboard</span>
                </a>
                <a href="LoadReviewsServlet" class="menu-item">
                    <i class="fas fa-star"></i>
                    <span>Feedback Received</span>
                </a>
                <a href="redeemCoins.jsp" class="menu-item">
                    <i class="fas fa-gift"></i>
                    <span>Redeem Coins</span>
                </a>
                <a href="deliveryHistory.jsp" class="menu-item">
                    <i class="fas fa-history"></i>
                    <span>Delivery History</span>
                </a>
                <a href="Logout.jsp" class="menu-item">
                    <i class="fas fa-sign-out-alt"></i>
                    <span>Logout</span>
                </a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="main-content">
            <!-- Header -->
            <div class="dashboard-header">
                <div class="welcome-section">
                    <div class="user-avatar">
                        <%= deliveryUsername != null ? deliveryUsername.substring(0, 1).toUpperCase() : "D" %>
                    </div>
                    <div class="welcome-text">
                        <h1>Welcome, <%= deliveryUsername %></h1>
                        <p>Delivery Partner Dashboard</p>
                    </div>
                </div>
                
                <div class="user-actions">
                    <a href="LoadReviewsServlet" class="btn btn-secondary">
                        <i class="fas fa-star"></i> View Feedback
                    </a>
                    <a href="Logout.jsp" class="btn btn-danger">
                        <i class="fas fa-sign-out-alt"></i> Logout
                    </a>
                </div>
            </div>

            <!-- Message Alert -->
            <%
                if (session.getAttribute("msg") != null) {
            %>
                <div class="message-alert success">
                    <i class="fas fa-check-circle"></i>
                    <p><%= session.getAttribute("msg") %></p>
                </div>
            <%
                    session.removeAttribute("msg");
                }
            %>

            <!-- Stats Section -->
            <div class="stats-section">
                <div class="stat-card">
                    <div class="stat-icon tasks">
                        <i class="fas fa-tasks"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-value">5</div>
                        <div class="stat-label">Completed Deliveries</div>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon meals">
                        <i class="fas fa-utensils"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-value">28</div>
                        <div class="stat-label">Meals Delivered</div>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon co2">
                        <i class="fas fa-leaf"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-value">65kg</div>
                        <div class="stat-label">CO₂ Saved</div>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon rating">
                        <i class="fas fa-star"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-value">4.8/5</div>
                        <div class="stat-label">Average Rating</div>
                    </div>
                </div>
            </div>

            <!-- Trust Score & Badges Section -->
            <div class="trust-section">
                <div class="trust-score">
                    <div class="score-circle">
                        <div class="score-value">${sessionScope.trustScore}</div>
                    </div>
                    <div class="score-text">
                        <h3>Trust Score</h3>
                        <p>Based on your delivery performance</p>
                    </div>
                </div>
                
                <div class="badges-container">
                    <h3>Your Trust Badge:</h3>
                    <c:choose>
                        <c:when test="${sessionScope.trustScore >= 90}">
                            <span class="badge gold"><i class="fas fa-crown"></i> Elite Partner</span>
                        </c:when>
                        <c:when test="${sessionScope.trustScore >= 70}">
                            <span class="badge silver"><i class="fas fa-award"></i> Trusted Partner</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bronze"><i class="fas fa-medal"></i> New Partner</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Coins Balance Section -->
            <div class="coins-section">
                <div class="coins-info">
                    <div class="coins-icon">
                        <i class="fas fa-coins"></i>
                    </div>
                    <div class="coins-text">
                        <h3>Your Coin Balance</h3>
                        <div class="coins-value"><%= session.getAttribute("coinsBalance") %> 🪙</div>
                    </div>
                </div>
                <a href="redeemCoins.jsp" class="btn btn-accent">
                    <i class="fas fa-gift"></i> Redeem Coins
                </a>
            </div>

            <!-- Chat with NGOs Section -->
            <div class="chat-section">
                <div class="section-header">
                    <i class="fas fa-comments"></i>
                    <h2>Chat with NGOs</h2>
                </div>
                <div class="table-container">
                    <%
                        Connection con = DBUtil.getConnection();
                        PreparedStatement pes = con.prepareStatement("SELECT id, username FROM users WHERE role = 'NGO'");
                        ResultSet res = pes.executeQuery();
                    %>
                    <table class="chat-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>NGO Name</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% while (res.next()) {
                                int ngoId = res.getInt("id");
                                String ngoUsername = res.getString("username");
                            %>
                                <tr>
                                    <td><%= ngoId %></td>
                                    <td><%= ngoUsername %></td>
                                    <td>
                                        <a href="chat.jsp?ngoId=<%= ngoId %>" class="btn btn-secondary">
                                            <i class="fas fa-comments"></i> Start Chat
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Tasks Section -->
            <div class="tasks-section">
                <div class="section-header">
                    <i class="fas fa-list-alt"></i>
                    <h2>Available Pickup Tasks</h2>
                </div>
                <div class="table-container">
                    <%
                        try (Connection conn = DBUtil.getConnection()) {
                            PreparedStatement ps = conn.prepareStatement(
                                "SELECT id, food_name, donor_username, accepted_by FROM donations WHERE status = 'ACCEPTED_BY_NGO' AND delivery_status = 'Pending'");
                            ResultSet rs = ps.executeQuery();
                            
                            if (!rs.isBeforeFirst()) {
                    %>
                                <div class="empty-state">
                                    <i class="fas fa-inbox"></i>
                                    <p>No available pickup tasks at the moment</p>
                                    <p>Check back later for new delivery opportunities</p>
                                </div>
                    <%
                            } else {
                    %>
                                <table class="tasks-table">
                                    <thead>
                                        <tr>
                                            <th>Donation ID</th>
                                            <th>Food Name</th>
                                            <th>Donor</th>
                                            <th>Accepted By NGO</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                    <%
                                while (rs.next()) {
                                    int donationId = rs.getInt("id");
                                    String foodName = rs.getString("food_name");
                                    String donor = rs.getString("donor_username");
                                    String ngo = rs.getString("accepted_by");
                    %>
                                    <tr>
                                        <td class="task-id"><%= donationId %></td>
                                        <td class="task-food"><%= foodName %></td>
                                        <td class="task-donor"><%= donor %></td>
                                        <td class="task-ngo"><%= ngo %></td>
                                        <td class="task-action">
                                            <form action="AcceptDeliveryServlet" method="post" class="task-form">
                                                <input type="hidden" name="donationId" value="<%= donationId %>" />
                                                <button type="submit" class="btn btn-primary">
                                                    <i class="fas fa-check-circle"></i> Accept Task
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                    <%
                                }
                    %>
                                    </tbody>
                                </table>
                    <%
                            }
                        } catch (Exception e) {
                    %>
                            <div class="empty-state">
                                <i class="fas fa-exclamation-triangle"></i>
                                <p>Error loading tasks</p>
                                <p>Please try again later</p>
                            </div>
                    <%
                            e.printStackTrace();
                        }
                    %>
                </div>
            </div>

            <div class="dashboard-footer">
                <p>CareBites Delivery Portal © 2023 | Making a difference one delivery at a time</p>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const taskForms = document.querySelectorAll('.task-form');
            
            taskForms.forEach(form => {
                form.addEventListener('submit', function(e) {
                    const button = this.querySelector('.btn');
                    button.innerHTML = '<span class="loading"></span> Accepting...';
                    button.disabled = true;
                });
            });
       
            // Refresh page every 60 seconds to check for new tasks
            setInterval(() => {
                console.log('Checking for new tasks...');
                // In a real application, you might want to use AJAX to check for new tasks
                // instead of refreshing the whole page
                // location.reload();
            }, 60000);
            
            // Animate trust score circle
            const trustScore = <%= session.getAttribute("trustScore") != null ? session.getAttribute("trustScore") : 75 %>;
            const scoreCircle = document.querySelector('.score-circle');
            if (scoreCircle) {
                scoreCircle.style.background = `conic-gradient(var(--primary) ${trustScore}%, #e0e0e0 0%)`;
            }
        });
    </script>
</body>
</html>