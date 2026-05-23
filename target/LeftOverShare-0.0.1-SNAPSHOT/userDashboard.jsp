<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Dashboard | CareBites</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #4CAF50;
            --primary-dark: #388E3C;
            --primary-light: #E8F5E9;
            --primary-gradient: linear-gradient(135deg, #4CAF50 0%, #388E3C 100%);
            --secondary: #FF9800;
            --secondary-gradient: linear-gradient(135deg, #FF9800 0%, #F57C00 100%);
            --accent: #2196F3;
            --accent-gradient: linear-gradient(135deg, #2196F3 0%, #1976D2 100%);
            --light: #f8f9fa;
            --dark: #343a40;
            --gray: #6c757d;
            --light-gray: #e9ecef;
            --success: #28a745;
            --danger: #dc3545;
            --warning: #ffc107;
            --info: #17a2b8;
            --border-radius: 16px;
            --border-radius-sm: 8px;
            --box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
            --box-shadow-hover: 0 12px 30px rgba(0, 0, 0, 0.15);
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e8f5e9 100%);
            color: #333;
            line-height: 1.6;
            min-height: 100vh;
            padding-bottom: 2rem;
        }

        .dashboard-container {
            max-width: 1300px;
            margin: 2rem auto;
            padding: 0 20px;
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
            position: relative;
            overflow: hidden;
        }

        .dashboard-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: var(--primary-gradient);
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .logo i {
            font-size: 2.2rem;
            color: var(--primary);
            background: var(--primary-light);
            width: 50px;
            height: 50px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            box-shadow: 0 4px 10px rgba(76, 175, 80, 0.2);
        }

        .logo h1 {
            font-size: 1.8rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin: 0;
            letter-spacing: -0.5px;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .welcome-text {
            font-size: 1.1rem;
            color: var(--gray);
            font-weight: 500;
        }

        .welcome-text strong {
            color: var(--primary-dark);
            font-weight: 600;
        }

        .notification-bell {
            position: relative;
        }

        .notification-bell .btn {
            background: var(--primary-light);
            border: none;
            width: 45px;
            height: 45px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            transition: var(--transition);
        }

        .notification-bell .btn:hover {
            background: var(--primary);
            color: white;
            transform: translateY(-2px);
        }

        .notification-bell .badge {
            position: absolute;
            top: -5px;
            right: -5px;
            font-size: 0.7rem;
            padding: 0.35em 0.5em;
        }

        /* Action Cards */
        .action-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.8rem;
            margin-bottom: 2.5rem;
        }

        .action-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 2rem 1.5rem;
            text-align: center;
            transition: var(--transition);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            height: 100%;
            position: relative;
            overflow: hidden;
            border: 1px solid rgba(76, 175, 80, 0.1);
        }

        .action-card::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 5px;
            background: var(--primary-gradient);
            transform: scaleX(0);
            transform-origin: left;
            transition: transform 0.5s ease;
        }

        .action-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--box-shadow-hover);
        }

        .action-card:hover::after {
            transform: scaleX(1);
        }

        .action-icon {
            font-size: 2.8rem;
            margin-bottom: 1.2rem;
            color: var(--primary);
            background: var(--primary-light);
            width: 80px;
            height: 80px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            box-shadow: 0 8px 20px rgba(76, 175, 80, 0.2);
            transition: var(--transition);
        }

        .action-card:hover .action-icon {
            transform: scale(1.1);
            background: var(--primary-gradient);
            color: white;
        }

        .action-card h3 {
            font-size: 1.3rem;
            margin-bottom: 0.8rem;
            color: var(--dark);
            font-weight: 600;
        }

        .action-card p {
            color: var(--gray);
            margin-bottom: 1.5rem;
            font-size: 0.95rem;
            line-height: 1.5;
        }

        .btn-action {
            background: var(--primary-gradient);
            color: white;
            border: none;
            padding: 0.8rem 1.8rem;
            border-radius: 50px;
            text-decoration: none;
            font-weight: 500;
            transition: var(--transition);
            display: inline-block;
            box-shadow: 0 4px 15px rgba(76, 175, 80, 0.3);
            position: relative;
            overflow: hidden;
            z-index: 1;
        }

        .btn-action::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 0%;
            height: 100%;
            background: var(--primary-dark);
            transition: all 0.5s;
            border-radius: 50px;
            z-index: -1;
        }

        .btn-action:hover {
            color: white;
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(76, 175, 80, 0.4);
        }

        .btn-action:hover::before {
            width: 100%;
        }

        /* Stats Section */
        .stats-section {
            margin-bottom: 2.5rem;
        }

        .section-title {
            font-size: 1.6rem;
            color: var(--primary-dark);
            margin-bottom: 1.8rem;
            padding-bottom: 0.8rem;
            border-bottom: 2px solid var(--primary-light);
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 600;
        }

        .section-title i {
            font-size: 1.8rem;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 1.8rem;
        }

        .stat-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.8rem 1.5rem;
            text-align: center;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: var(--primary-gradient);
            opacity: 0.03;
            z-index: 0;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--box-shadow-hover);
        }

        .stat-icon {
            font-size: 2.5rem;
            margin-bottom: 1rem;
            color: var(--primary);
            position: relative;
            z-index: 1;
        }

        .stat-value {
            font-size: 2.2rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
            position: relative;
            z-index: 1;
        }

        .stat-label {
            color: var(--gray);
            font-size: 0.95rem;
            font-weight: 500;
            position: relative;
            z-index: 1;
        }

        /* Badges Section */
        .badges-section {
            margin-bottom: 2.5rem;
        }

        .badges-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
            gap: 1.5rem;
        }

        .badge-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.5rem 1rem;
            text-align: center;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .badge-card:hover {
            transform: translateY(-5px) scale(1.03);
            box-shadow: var(--box-shadow-hover);
        }

        .badge-icon {
            font-size: 2.5rem;
            margin-bottom: 0.8rem;
            color: var(--warning);
            position: relative;
        }

        .badge-name {
            font-weight: 600;
            color: var(--dark);
            font-size: 0.95rem;
        }

        .no-badges {
            grid-column: 1 / -1;
            text-align: center;
            padding: 3rem;
            color: var(--gray);
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
        }

        .no-badges i {
            font-size: 4rem;
            margin-bottom: 1.5rem;
            color: #ddd;
            display: block;
        }

        /* DreamDrop Form */
        .dreamdrop-section {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 2.5rem;
            margin-bottom: 2.5rem;
            position: relative;
            overflow: hidden;
        }

        .dreamdrop-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(33, 150, 243, 0.03) 0%, rgba(25, 118, 210, 0.05) 100%);
            z-index: 0;
        }

        .dream-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-top: 1.8rem;
            position: relative;
            z-index: 1;
        }

        .form-group {
            margin-bottom: 1rem;
        }

        .form-label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 500;
            color: var(--dark);
        }

        .form-control {
            width: 100%;
            padding: 1rem 1.2rem;
            border: 1px solid #ddd;
            border-radius: var(--border-radius-sm);
            font-size: 1rem;
            transition: var(--transition);
            background: var(--light);
            font-family: 'Poppins', sans-serif;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--accent);
            box-shadow: 0 0 0 3px rgba(33, 150, 243, 0.2);
            background: white;
        }

        .btn-submit {
            background: var(--accent-gradient);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 50px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            grid-column: 1 / -1;
            justify-self: center;
            margin-top: 1rem;
            width: auto;
            box-shadow: 0 5px 15px rgba(33, 150, 243, 0.3);
            font-family: 'Poppins', sans-serif;
            letter-spacing: 0.5px;
        }

        .btn-submit:hover {
            background: linear-gradient(135deg, #1976D2 0%, #0D47A1 100%);
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(33, 150, 243, 0.4);
        }

        /* Messages */
        .alert-message {
            padding: 1.2rem 1.5rem;
            border-radius: var(--border-radius-sm);
            margin-bottom: 1.8rem;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 12px;
            box-shadow: var(--box-shadow);
        }

        .alert-success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .alert-error {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

        /* Footer */
        .dashboard-footer {
            text-align: center;
            color: var(--gray);
            margin-top: 3.5rem;
            padding-top: 2rem;
            border-top: 1px solid #eee;
            font-size: 0.95rem;
        }

        /* Toast Notification */
        #badgeToastContainer {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 2000;
        }

        .toast {
            background: var(--success);
            color: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            border: none;
            overflow: hidden;
        }

        .toast-body {
            padding: 1rem 1.2rem;
        }

        /* Donation Accepted Alert */
        .alert-box {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.8rem;
            margin-bottom: 2rem;
            border-left: 5px solid var(--success);
        }

        .alert-box h3 {
            color: var(--success);
            margin-bottom: 1rem;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-box h3 i {
            font-size: 1.5rem;
        }

        .alert-box p {
            margin-bottom: 0.8rem;
            font-weight: 500;
            color: var(--dark);
        }

        .alert-box ul {
            margin-left: 1.5rem;
            margin-bottom: 1.5rem;
        }

        .alert-box ul li {
            margin-bottom: 0.5rem;
        }

        /* Call Modal */
        .modal-content {
            border-radius: var(--border-radius);
            overflow: hidden;
            border: none;
            box-shadow: var(--box-shadow-hover);
        }

        .modal-header {
            background: var(--primary-gradient);
            color: white;
            border-bottom: none;
        }

        .modal-title {
            font-weight: 600;
        }

        .btn-close {
            filter: invert(1);
        }

        /* Status Elements */
        .status {
            padding: 0.5rem 1rem;
            border-radius: 50px;
            background: var(--light);
            display: inline-block;
            font-weight: 500;
            margin-bottom: 0.5rem;
        }

        .status.danger {
            background: #f8d7da;
            color: #721c24;
        }

        /* Responsive Design */
        @media (max-width: 992px) {
            .dashboard-header {
                flex-direction: column;
                text-align: center;
                padding: 1.5rem;
            }
            
            .user-info {
                flex-direction: column;
                gap: 0.8rem;
            }
            
            .action-cards {
                grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .badges-grid {
                grid-template-columns: repeat(3, 1fr);
            }
            
            .dream-form {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .dashboard-container {
                margin: 1.5rem auto;
                padding: 0 15px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .badges-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .section-title {
                font-size: 1.4rem;
            }
            
            .dreamdrop-section {
                padding: 1.8rem;
            }
        }

        @media (max-width: 576px) {
            .badges-grid {
                grid-template-columns: 1fr;
            }
            
            .logo h1 {
                font-size: 1.5rem;
            }
            
            .stat-value {
                font-size: 1.8rem;
            }
            
            .action-card {
                padding: 1.5rem 1rem;
            }
            
            .alert-box {
                padding: 1.2rem;
            }
        }

        /* Animation for elements */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .dashboard-header,
        .action-card,
        .stat-card,
        .badge-card,
        .dreamdrop-section {
            animation: fadeIn 0.6s ease-out;
        }

        .action-card:nth-child(2) { animation-delay: 0.1s; }
        .action-card:nth-child(3) { animation-delay: 0.2s; }
        .action-card:nth-child(4) { animation-delay: 0.3s; }
    </style>
    
</head>
<body>
    <div class="dashboard-container">
        <!-- Header -->
        <div class="dashboard-header">
            <div class="logo">
                <i class="fas fa-hand-holding-heart"></i>
                <h1>CareBites</h1>
            </div>
            <div class="user-info">
                <div class="welcome-text">
                    Welcome, <strong><%= (String) session.getAttribute("username") %></strong>
                </div>
                <div class="notification-bell">
                    <a href="api/notifications" class="btn btn-light position-relative">
                        <i class="fas fa-bell"></i>
                        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" id="notificationCount">0</span>
                    </a>
                </div>
            </div>
        </div>

        <!-- Messages -->
        <%
            String msg = request.getParameter("msg");
            String error = request.getParameter("error");
            if (msg != null) {
        %>
            <div class="alert-message alert-success">
                <i class="fas fa-check-circle"></i> <%= msg %>
            </div>
        <% } else if (error != null) { %>
            <div class="alert-message alert-error">
                <i class="fas fa-exclamation-circle"></i> <%= error %>
            </div>
        <% } %>

        <!-- Donation Accepted Alert -->
        <%
            String donorName = (String) session.getAttribute("donorName");
            String donorEmail = (String) session.getAttribute("donorEmail");
            String donorPhone = (String) session.getAttribute("donorPhone");
            String donorAddress = (String) session.getAttribute("donorAddress");

            if (donorName != null && donorEmail != null) {
        %>
            <div class="alert-box">
                <h3><i class="fas fa-check-circle"></i> Donation Accepted Successfully!</h3>
                <p>Donor Contact Information:</p>
                <ul>
                    <li><strong>Name:</strong> <%= donorName %></li>
                    <li><strong>Email:</strong> <%= donorEmail %></li>
                    <% if (donorPhone != null) { %>
                        <li><strong>Phone:</strong> <%= donorPhone %></li>
                    <% } %>
                    <% if (donorAddress != null) { %>
                        <li><strong>Address:</strong> <%= donorAddress %></li>
                    <% } %>
                </ul>
                <p>Please contact the donor to arrange pickup.</p>
            </div>
        <%
                // Clear session attributes after showing
                session.removeAttribute("donorName");
                session.removeAttribute("donorEmail");
                session.removeAttribute("donorPhone");
                session.removeAttribute("donorAddress");
            }
        %>

        <!-- Action Cards -->
        <div class="action-cards">
            <div class="action-card">
                <div class="action-icon">
                    <i class="fas fa-hand-holding-heart"></i>
                </div>
                <h3>Donate Food</h3>
                <p>Share your leftover food with those in need</p>
                <a href="donateFood.jsp" class="btn-action">Donate Now</a>
            </div>
            
            <div class="action-card">
                <div class="action-icon">
                    <i class="fas fa-info-circle"></i>
                </div>
                <h3>View Status</h3>
                <p>Check the status of your donations</p>
                <a href="viewStatus.jsp" class="btn-action">Check Status</a>
            </div>
            
            <div class="action-card">
                <div class="action-icon">
                    <i class="fas fa-calendar-alt"></i>
                </div>
                <h3>DreamDrops</h3>
                <p>Schedule future donations</p>
                <a href="viewDreamDrops.jsp" class="btn-action">View DreamDrops</a>
            </div>
            
            <div class="action-card">
                <div class="action-icon">
                    <i class="fas fa-sign-out-alt"></i>
                </div>
                <h3>Logout</h3>
                <p>Securely sign out of your account</p>
                <a href="Logout.jsp" class="btn-action">Logout</a>
            </div>
        </div>

        <!-- User Stats -->
        <%
            String username = (String) session.getAttribute("username");
            int streak = 0, totalDonations = 0, mealsSaved = 0;
            double co2SavedTotal = 0.0;
            List<String> badges = new ArrayList<>();

            if (username != null) {
                try (Connection conn = DBUtil.getConnection()) {
                    // Fetch stats
                    PreparedStatement ps = conn.prepareStatement(
                        "SELECT donation_streak, total_donations, meals_saved, co2_saved_total, id FROM users WHERE username=?");
                    ps.setString(1, username);
                    ResultSet rs = ps.executeQuery();
                    int userId = 0;
                    if (rs.next()) {
                        streak = rs.getInt("donation_streak");
                        totalDonations = rs.getInt("total_donations");
                        mealsSaved = rs.getInt("meals_saved");
                        co2SavedTotal = rs.getDouble("co2_saved_total");
                        userId = rs.getInt("id");
                    }
                    rs.close();
                    ps.close();

                    // Fetch badges
                    if (userId > 0) {
                        PreparedStatement ps2 = conn.prepareStatement(
                            "SELECT badge_name FROM user_badges WHERE user_id=?");
                        ps2.setInt(1, userId);
                        ResultSet rs2 = ps2.executeQuery();
                        while (rs2.next()) {
                            badges.add(rs2.getString("badge_name"));
                        }
                        rs2.close();
                        ps2.close();
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        %>

        <div class="stats-section">
            <h2 class="section-title">
                <i class="fas fa-chart-line"></i> Your Impact Stats
            </h2>
            
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon">🔥</div>
                    <div class="stat-value"><%= streak %></div>
                    <div class="stat-label">Day Streak</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">🍱</div>
                    <div class="stat-value"><%= totalDonations %></div>
                    <div class="stat-label">Total Donations</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">🍲</div>
                    <div class="stat-value"><%= mealsSaved %></div>
                    <div class="stat-label">Meals Saved</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">🌍</div>
                    <div class="stat-value"><%= String.format("%.2f", co2SavedTotal) %></div>
                    <div class="stat-label">CO₂ Saved (kg)</div>
                </div>
            </div>
        </div>

        <!-- Badges Section -->
        <div class="badges-section">
            <h2 class="section-title">
                <i class="fas fa-trophy"></i> Your Badges
            </h2>
            
            <div class="badges-grid">
                <%
                    if (badges.isEmpty()) {
                %>
                    <div class="no-badges">
                        <i class="fas fa-medal"></i>
                        <p>No badges yet. Start donating to unlock achievements!</p>
                    </div>
                <%
                    } else {
                        for (String badge : badges) {
                %>
                    <div class="badge-card">
                        <div class="badge-icon">
                            <i class="fas fa-medal"></i>
                        </div>
                        <div class="badge-name"><%= badge %></div>
                    </div>
                <%
                        }
                    }
                %>
            </div>
        </div>

        <!-- DreamDrop Form -->
        <div class="dreamdrop-section">
            <h2 class="section-title">
                <i class="fas fa-calendar-plus"></i> Schedule a DreamDrop
            </h2>
            <p>Plan a future food donation in advance</p>
            
            <form class="dream-form" action="CreateDreamDropServlet" method="post">
                <div class="form-group">
                    <label class="form-label" for="foodItem">Food Item</label>
                    <input type="text" name="foodItem" id="foodItem" class="form-control" placeholder="e.g., Pizza, Sandwiches, Fruits" required>
                </div>
                
                <div class="form-group">
                    <label class="form-label" for="quantity">Quantity</label>
                    <input type="number" name="quantity" id="quantity" class="form-control" placeholder="How many portions?" min="1" required>
                </div>
                
                <div class="form-group">
                    <label class="form-label" for="scheduledDate">Scheduled Date</label>
                    <input type="date" name="scheduledDate" id="scheduledDate" class="form-control" required min="<%= java.time.LocalDate.now() %>">
                </div>
                
                <div class="form-group">
                    <label class="form-label" for="location">Pickup Location</label>
                    <input type="text" name="location" id="location" class="form-control" placeholder="Address or location details" required>
                </div>
                
                <button type="submit" class="btn-submit">
                    <i class="fas fa-plus-circle"></i> Schedule DreamDrop
                </button>
            </form>
        </div>

        <!-- Incoming Call Modal -->
        <div class="modal fade" id="incomingCallModal" tabindex="-1" aria-labelledby="incomingCallLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content text-center">
                    <div class="modal-header">
                        <h5 class="modal-title" id="incomingCallLabel">Incoming Call</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" id="rejectBtn"></button>
                    </div>
                    <div class="modal-body">
                        <p id="callerName">Delivery partner is calling...</p>
                        <audio id="ringtone" src="ringtone.mp3" loop></audio>
                        <div class="mt-3">
                            <button id="acceptBtn" class="btn btn-success me-2">Accept</button>
                            <button id="declineBtn" class="btn btn-danger">Reject</button>
                        </div>  
                    </div>
                </div>
            </div>
        </div>

        <!-- Incoming Call UI -->
        <div class="mt-4">
            <h3><i class="fas fa-phone-alt me-2"></i>Voice Call</h3>
            <div class="status" id="callStatus">Ready</div>
            <button id="hangupBtn" class="btn btn-danger mt-2" disabled>Hang up</button>
            <audio id="remoteAudio" autoplay></audio>
        </div>

        <!-- Footer -->
        <div class="dashboard-footer">
            <p>CareBites © 2025 — Making a difference, one meal at a time</p>
        </div>
    </div>

    <!-- Badge Toast Container -->
    <div id="badgeToastContainer"></div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function showBadgeToast(title, message) {
            const container = document.getElementById("badgeToastContainer");
            const toastEl = document.createElement("div");
            toastEl.className = "toast align-items-center text-bg-success border-0 mb-2";
            toastEl.setAttribute("role", "alert");
            toastEl.setAttribute("aria-live", "assertive");
            toastEl.setAttribute("aria-atomic", "true");
            toastEl.innerHTML = `
                <div class="d-flex">
                    <div class="toast-body">
                        <strong>${title}</strong><br>${message}
                    </div>
                    <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
                </div>`;
            container.appendChild(toastEl);
            const bsToast = new bootstrap.Toast(toastEl, { delay: 4000 });
            bsToast.show();
        }

        // Poll badge notifications every 5 sec
        setInterval(() => {
            fetch("api/badge-notifications")
                .then(res => res.json())
                .then(data => {
                    data.forEach(n => {
                        showBadgeToast(n.title, n.message);
                    });
                })
                .catch(err => console.error("Error fetching badge notifications:", err));
        }, 5000);

        // WebRTC/WebSocket Script
        <%
            String contextPath = request.getContextPath();
            String userId = (String) session.getAttribute("username");
        %>
        const contextPath = "<%= contextPath %>";
        const me = "<%= userId != null ? userId : "" %>";
        const role = "user";
        const wsUrl = (location.protocol === "https:" ? "wss://" : "ws://")
                    + location.host + contextPath + "/call";

        const rtcConfig = {
            iceServers: [{ urls: "stun:stun.l.google.com:19302" }]
        };

        let socket, pc, localStream, callerId = null;
        const statusEl = document.getElementById("callStatus");
        const hangupBtn = document.getElementById("hangupBtn");
        const remoteAudio = document.getElementById("remoteAudio");

        function setStatus(text, isError = false) {
            statusEl.textContent = text;
            statusEl.className = "status" + (isError ? " danger" : "");
        }

        function ensureSocket() {
            return new Promise(resolve => {
                if (socket && socket.readyState === WebSocket.OPEN) return resolve();
                socket = new WebSocket(wsUrl);
                socket.onopen = () => {
                    socket.send(JSON.stringify({ type: "register", userId: me, role }));
                    resolve();
                };
                socket.onmessage = async event => {
                    const data = JSON.parse(event.data);
                    if (data.type === "error") {
                        setStatus("Error: " + data.message, true);
                    }
                    else if (data.type === "ack" && data.status === "registered") {
                        setStatus("Registered");
                    }
                    else if (data.type === "offer") {
                        callerId = data.from;
                        document.getElementById("callerName").textContent =
                            `${callerId} is calling...`;

                        const ringtone = document.getElementById("ringtone");
                        ringtone.play().catch(e => console.warn("Autoplay blocked:", e));

                        const modal = new bootstrap.Modal(
                            document.getElementById("incomingCallModal")
                        );
                        modal.show();

                        document.getElementById("acceptBtn").onclick = async () => {
                            ringtone.pause();
                            ringtone.currentTime = 0;
                            modal.hide();

                            try {
                                setStatus("Connecting...");
                                localStream = await navigator.mediaDevices.getUserMedia({ audio: true });
                                pc = new RTCPeerConnection(rtcConfig);
                                localStream.getTracks().forEach(t => pc.addTrack(t, localStream));

                                pc.onicecandidate = e => {
                                    if (e.candidate) {
                                        socket.send(JSON.stringify({
                                            type: "candidate",
                                            candidate: e.candidate,
                                            to: callerId
                                        }));
                                    }
                                };

                                pc.ontrack = e => { remoteAudio.srcObject = e.streams[0]; };

                                await pc.setRemoteDescription(
                                    new RTCSessionDescription(data.offer)
                                );
                                const answer = await pc.createAnswer();
                                await pc.setLocalDescription(answer);

                                socket.send(JSON.stringify({
                                    type: "answer",
                                    answer,
                                    to: callerId
                                }));

                                setStatus("Connected");
                                hangupBtn.disabled = false;
                            } catch (err) {
                                console.error(err);
                                setStatus("Failed to answer: " + err.message, true);
                                cleanup();
                            }
                        };

                        const reject = () => {
                            ringtone.pause();
                            ringtone.currentTime = 0;
                            modal.hide();
                            setStatus("Call declined");
                            socket.send(JSON.stringify({ type: "hangup", to: callerId }));
                        };
                        document.getElementById("declineBtn").onclick = reject;
                        document.getElementById("rejectBtn").onclick = reject;
                    }
                    else if (data.type === "candidate") {
                        try {
                            await pc?.addIceCandidate(new RTCIceCandidate(data.candidate));
                        } catch (e) {}
                    }
                    else if (data.type === "hangup") {
                        endCallUI("Delivery partner hung up");
                    }
                };
                socket.onerror = () => setStatus("Signaling error", true);
                socket.onclose = () => setStatus("Disconnected");
            });
        }

        function hangup() {
            if (callerId) {
                try {
                    socket?.send(JSON.stringify({ type: "hangup", to: callerId }));
                } catch {}
            }
            endCallUI("You hung up");
        }

        function endCallUI(reason) {
            setStatus(reason || "Call ended");
            hangupBtn.disabled = true;
            cleanup();
            callerId = null;
        }

        function cleanup() {
            if (localStream) {
                localStream.getTracks().forEach(t => t.stop());
                localStream = null;
            }
            if (pc) {
                try { pc.close(); } catch {}
                pc = null;
            }
        }

        if (me) ensureSocket();
        hangupBtn.addEventListener("click", hangup);
    </script>
</body>
</html>