<%@ page import="java.sql.*, java.util.*,com.leftovershare.model.DreamDrop,com.leftovershare.utill.DBUtil" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page session="true" %>
<%
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>DreamDrops History - LeftoverShare</title>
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
            --gradient-dream: linear-gradient(135deg, #9C27B0, #E91E63);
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
            min-height: 100vh;
        }

        /* Header Styles */
        .header {
            background: var(--white);
            box-shadow: var(--shadow);
            padding: 1rem 0;
            position: sticky;
            top: 0;
            z-index: 100;
        }

        .header-container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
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
            font-size: 1.8rem;
            color: var(--primary);
        }

        .logo-text span {
            color: var(--secondary);
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 1rem;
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
        }

        /* Main Content */
        .main-container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 2rem 20px;
        }

        /* Page Header */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .page-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2.2rem;
            color: var(--primary-dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .page-title i {
            color: var(--gradient-dream);
        }

        .page-actions {
            display: flex;
            gap: 1rem;
        }

        .btn {
            padding: 0.8rem 1.5rem;
            border-radius: 50px;
            font-weight: 500;
            font-size: 1rem;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            outline: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
        }

        .btn-primary {
            background: var(--gradient-primary);
            color: var(--white);
            box-shadow: 0 4px 15px rgba(46, 125, 50, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(46, 125, 50, 0.4);
        }

        .btn-secondary {
            background: transparent;
            color: var(--primary);
            border: 2px solid var(--primary);
        }

        .btn-secondary:hover {
            background: rgba(46, 125, 50, 0.1);
            transform: translateY(-2px);
        }

        .btn-dream {
            background: var(--gradient-dream);
            color: var(--white);
            box-shadow: 0 4px 15px rgba(156, 39, 176, 0.3);
        }

        .btn-dream:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(156, 39, 176, 0.4);
        }

        /* Hero Section */
        .hero-section {
            background: var(--white);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2.5rem;
            margin-bottom: 2rem;
            text-align: center;
            position: relative;
            overflow: hidden;
        }

        .hero-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 5px;
            background: var(--gradient-dream);
        }

        .hero-icon {
            font-size: 4rem;
            color: var(--gradient-dream);
            margin-bottom: 1rem;
            animation: float 3s ease-in-out infinite;
        }

        @keyframes float {
            0% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
            100% { transform: translateY(0px); }
        }

        .hero-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2rem;
            color: var(--primary-dark);
            margin-bottom: 1rem;
        }

        .hero-subtitle {
            font-size: 1.1rem;
            color: var(--text-light);
            max-width: 600px;
            margin: 0 auto 2rem;
        }

        /* Stats Section */
        .stats-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--white);
            border-radius: 15px;
            box-shadow: var(--shadow);
            padding: 1.5rem;
            display: flex;
            align-items: center;
            gap: 1rem;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: var(--white);
        }

        .stat-icon.total {
            background: var(--gradient-dream);
        }

        .stat-icon.pending {
            background: var(--gradient-secondary);
        }

        .stat-icon.claimed {
            background: var(--gradient-primary);
        }

        .stat-icon.completed {
            background: linear-gradient(135deg, #4CAF50, #8BC34A);
        }

        .stat-info {
            flex: 1;
        }

        .stat-value {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2rem;
            color: var(--primary-dark);
            line-height: 1;
        }

        .stat-label {
            color: var(--text-light);
            font-size: 0.9rem;
        }

        /* DreamDrops Table */
        .table-section {
            background: var(--white);
            border-radius: 15px;
            box-shadow: var(--shadow);
            overflow: hidden;
            margin-bottom: 2rem;
        }

        .section-header {
            background: var(--gradient-dream);
            color: var(--white);
            padding: 1.5rem 2rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .section-header h2 {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.5rem;
            margin: 0;
        }

        .table-container {
            overflow-x: auto;
        }

        .dreamdrops-table {
            width: 100%;
            border-collapse: collapse;
        }

        .dreamdrops-table th {
            background-color: rgba(156, 39, 176, 0.1);
            color: var(--primary-dark);
            font-weight: 600;
            text-align: left;
            padding: 1.2rem 1rem;
            border-bottom: 2px solid #E1BEE7;
        }

        .dreamdrops-table td {
            padding: 1rem;
            border-bottom: 1px solid #eee;
            vertical-align: middle;
        }

        .dreamdrops-table tr:hover {
            background-color: rgba(156, 39, 176, 0.05);
        }

        .dreamdrop-id {
            font-weight: 600;
            color: var(--primary-dark);
        }

        .food-item {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .food-icon {
            color: var(--secondary);
        }

        .quantity {
            font-weight: 500;
            background: var(--gray-light);
            padding: 0.3rem 0.6rem;
            border-radius: 20px;
            display: inline-block;
        }

        .location {
            color: var(--text-light);
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .scheduled-date {
            font-family: monospace;
            background: var(--gray-light);
            padding: 0.3rem 0.6rem;
            border-radius: 5px;
            font-size: 0.9rem;
        }

        .status-badge {
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 500;
            text-transform: uppercase;
            display: inline-block;
        }

        .status-pending {
            background: rgba(255, 152, 0, 0.1);
            color: #EF6C00;
        }

        .status-claimed {
            background: rgba(76, 175, 80, 0.1);
            color: var(--primary);
        }

        .status-completed {
            background: rgba(76, 175, 80, 0.2);
            color: var(--primary-dark);
        }

        .status-cancelled {
            background: rgba(244, 67, 54, 0.1);
            color: var(--accent);
        }

        .claimed-by {
            display: flex;
            align-items: center;
            gap: 5px;
            color: var(--primary);
            font-weight: 500;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem;
            color: var(--text-light);
        }

        .empty-icon {
            font-size: 4rem;
            margin-bottom: 1rem;
            color: #E1BEE7;
        }

        .empty-title {
            font-size: 1.5rem;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
        }

        .empty-description {
            margin-bottom: 1.5rem;
        }

        /* Impact Section */
        .impact-section {
            background: var(--white);
            border-radius: 15px;
            box-shadow: var(--shadow);
            padding: 2rem;
            margin-bottom: 2rem;
        }

        .impact-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.3rem;
            color: var(--primary-dark);
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .impact-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
        }

        .impact-item {
            text-align: center;
            padding: 1.5rem;
            background: var(--gradient-dream);
            border-radius: 10px;
            color: var(--white);
            transition: var(--transition);
        }

        .impact-item:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(156, 39, 176, 0.3);
        }

        .impact-value {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2rem;
            margin-bottom: 0.5rem;
        }

        .impact-label {
            font-size: 0.9rem;
            opacity: 0.9;
        }

        /* Filter Section */
        .filter-section {
            background: var(--white);
            border-radius: 15px;
            box-shadow: var(--shadow);
            padding: 1.5rem 2rem;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 1rem;
            flex-wrap: wrap;
        }

        .filter-label {
            font-weight: 600;
            color: var(--primary-dark);
        }

        .filter-options {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .filter-option {
            padding: 0.5rem 1rem;
            background: var(--gray-light);
            border-radius: 20px;
            cursor: pointer;
            transition: var(--transition);
            font-size: 0.9rem;
        }

        .filter-option:hover {
            background: #e0e0e0;
        }

        .filter-option.active {
            background: var(--gradient-dream);
            color: var(--white);
        }

        /* Footer */
        .footer {
            text-align: center;
            color: var(--text-light);
            margin-top: 3rem;
            padding-top: 2rem;
            border-top: 1px solid #ddd;
            font-size: 0.9rem;
        }

        /* Error Message */
        .error-message {
            background: rgba(244, 67, 54, 0.1);
            color: var(--accent);
            padding: 1rem;
            border-radius: 10px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 10px;
            border-left: 4px solid var(--accent);
        }

        /* Responsive Styles */
        @media (max-width: 768px) {
            .main-container {
                padding: 1rem 15px;
            }
            
            .page-header {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .page-title {
                font-size: 1.8rem;
            }
            
            .stats-section {
                grid-template-columns: 1fr;
            }
            
            .stat-card {
                flex-direction: column;
                text-align: center;
            }
            
            .table-container {
                font-size: 0.9rem;
            }
            
            .dreamdrops-table th,
            .dreamdrops-table td {
                padding: 0.8rem 0.5rem;
            }
            
            .impact-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .filter-section {
                flex-direction: column;
                align-items: flex-start;
            }
        }

        @media (max-width: 480px) {
            .header-container {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
            }
            
            .page-title {
                font-size: 1.5rem;
            }
            
            .page-actions {
                flex-direction: column;
                width: 100%;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
            
            .impact-grid {
                grid-template-columns: 1fr;
            }
            
            .section-header {
                padding: 1rem;
            }
            
            .hero-section {
                padding: 1.5rem;
            }
        }

        /* Animation Keyframes */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .animated {
            animation: fadeIn 0.8s ease forwards;
        }

        .delay-1 { animation-delay: 0.2s; }
        .delay-2 { animation-delay: 0.4s; }
        .delay-3 { animation-delay: 0.6s; }
    </style>
</head>
<body>
    <!-- Header -->
    <header class="header">
        <div class="header-container">
            <div class="logo">
                <div class="logo-icon"><i class="fas fa-utensils"></i></div>
                <div class="logo-text">Leftover<span>Share</span></div>
            </div>
            
            <div class="user-info">
                <div class="user-avatar">
                    <%= username != null ? username.substring(0, 1).toUpperCase() : "U" %>
                </div>
                <div class="user-details">
                    <div class="user-name"><%= username %></div>
                    <div class="user-role">DreamDrop User</div>
                </div>
            </div>
        </div>
    </header>

    <!-- Main Content -->
    <div class="main-container">
        <!-- Page Header -->
        <div class="page-header animated">
            <h1 class="page-title">
                <i class="fas fa-cloud-upload-alt"></i> DreamDrops History
            </h1>
            <div class="page-actions">
                <a href="userDashboard.jsp" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <a href="createDreamDrop.jsp" class="btn btn-dream">
                    <i class="fas fa-plus"></i> New DreamDrop
                </a>
            </div>
        </div>

        <%
            List<DreamDrop> dreamDrops = new ArrayList<>();
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                con = DBUtil.getConnection();

                String query = "SELECT * FROM dream_drops ORDER BY scheduled_date DESC";
                ps = con.prepareStatement(query);
                rs = ps.executeQuery();

                while (rs.next()) {
                    DreamDrop drop = new DreamDrop();
                    drop.setId(rs.getInt("id"));
                    drop.setUserId(rs.getInt("user_id"));
                    drop.setFoodItem(rs.getString("food_item"));
                    drop.setQuantity(rs.getInt("quantity"));
                    drop.setScheduledDate(rs.getDate("scheduled_date"));
                    drop.setLocation(rs.getString("location"));
                    drop.setStatus(rs.getString("status"));
                    drop.setClaimedBy((Integer) rs.getObject("claimed_by"));
                    dreamDrops.add(drop);
                }
            } catch (Exception e) {
        %>
                <div class="error-message animated">
                    <i class="fas fa-exclamation-triangle"></i>
                    <span>Error loading DreamDrops: <%= e.getMessage() %></span>
                </div>
        <%
                e.printStackTrace();
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception ex) {}
                try { if (ps != null) ps.close(); } catch (Exception ex) {}
                try { if (con != null) con.close(); } catch (Exception ex) {}
            }
        %>

        <!-- Hero Section -->
        <section class="hero-section animated">
            <div class="hero-icon">
                <i class="fas fa-cloud-upload-alt"></i>
            </div>
            <h2 class="hero-title">Your DreamDrop Contributions</h2>
            <p class="hero-subtitle">Track all your scheduled food donations and see their impact on reducing food waste in your community.</p>
        </section>

        <!-- Stats Section -->
        <div class="stats-section">
            <div class="stat-card animated delay-1">
                <div class="stat-icon total">
                    <i class="fas fa-cloud-upload-alt"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= dreamDrops.size() %></div>
                    <div class="stat-label">Total DreamDrops</div>
                </div>
            </div>
            
            <%
                int pendingCount = 0;
                int claimedCount = 0;
                int completedCount = 0;
                
                for (DreamDrop drop : dreamDrops) {
                    if ("Pending".equalsIgnoreCase(drop.getStatus())) {
                        pendingCount++;
                    } else if ("Claimed".equalsIgnoreCase(drop.getStatus())) {
                        claimedCount++;
                    } else if ("Completed".equalsIgnoreCase(drop.getStatus())) {
                        completedCount++;
                    }
                }
            %>
            
            <div class="stat-card animated delay-1">
                <div class="stat-icon pending">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= pendingCount %></div>
                    <div class="stat-label">Pending</div>
                </div>
            </div>
            
            <div class="stat-card animated delay-2">
                <div class="stat-icon claimed">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= claimedCount %></div>
                    <div class="stat-label">Claimed</div>
                </div>
            </div>
            
            <div class="stat-card animated delay-2">
                <div class="stat-icon completed">
                    <i class="fas fa-flag-checkered"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= completedCount %></div>
                    <div class="stat-label">Completed</div>
                </div>
            </div>
        </div>

        <!-- Filter Section -->
        <div class="filter-section animated delay-1">
            <div class="filter-label">Filter by Status:</div>
            <div class="filter-options">
                <div class="filter-option active" data-filter="all">All</div>
                <div class="filter-option" data-filter="pending">Pending</div>
                <div class="filter-option" data-filter="claimed">Claimed</div>
                <div class="filter-option" data-filter="completed">Completed</div>
            </div>
        </div>

        <!-- DreamDrops Table -->
        <section class="table-section animated delay-1">
            <div class="section-header">
                <i class="fas fa-history"></i>
                <h2>DreamDrop History</h2>
            </div>
            
            <div class="table-container">
                <% if (dreamDrops.isEmpty()) { %>
                    <div class="empty-state">
                        <div class="empty-icon">
                            <i class="fas fa-inbox"></i>
                        </div>
                        <h3 class="empty-title">No DreamDrops Yet</h3>
                        <p class="empty-description">You haven't created any DreamDrops yet. Schedule your first food donation today!</p>
                        <a href="createDreamDrop.jsp" class="btn btn-dream">
                            <i class="fas fa-plus"></i> Create Your First DreamDrop
                        </a>
                    </div>
                <% } else { %>
                    <table class="dreamdrops-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Food Item</th>
                                <th>Quantity</th>
                                <th>Scheduled Date</th>
                                <th>Location</th>
                                <th>Status</th>
                                <th>Claimed By</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (DreamDrop drop : dreamDrops) { 
                                String status = drop.getStatus();
                                String statusClass = "";
                                
                                if ("Pending".equalsIgnoreCase(status)) {
                                    statusClass = "status-pending";
                                } else if ("Claimed".equalsIgnoreCase(status)) {
                                    statusClass = "status-claimed";
                                } else if ("Completed".equalsIgnoreCase(status)) {
                                    statusClass = "status-completed";
                                } else {
                                    statusClass = "status-cancelled";
                                }
                            %>
                                <tr class="dreamdrop-row" data-status="<%= status.toLowerCase() %>">
                                    <td class="dreamdrop-id">#<%= drop.getId() %></td>
                                    <td>
                                        <div class="food-item">
                                            <i class="fas fa-utensils food-icon"></i>
                                            <%= drop.getFoodItem() %>
                                        </div>
                                    </td>
                                    <td><span class="quantity"><%= drop.getQuantity() %> units</span></td>
                                    <td class="scheduled-date"><%= drop.getScheduledDate() %></td>
                                    <td>
                                        <div class="location">
                                            <i class="fas fa-map-marker-alt"></i>
                                            <%= drop.getLocation() %>
                                        </div>
                                    </td>
                                    <td>
                                        <span class="status-badge <%= statusClass %>"><%= status %></span>
                                    </td>
                                    <td>
                                        <% if (drop.getClaimedBy() != null) { %>
                                            <div class="claimed-by">
                                                <i class="fas fa-user-check"></i> User #<%= drop.getClaimedBy() %>
                                            </div>
                                        <% } else { %>
                                            <span style="color: var(--text-light);">Not Claimed</span>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </section>

        <!-- Impact Section -->
        <section class="impact-section animated delay-2">
            <h2 class="impact-title">
                <i class="fas fa-chart-line"></i> Your DreamDrop Impact
            </h2>
            <p>Your scheduled donations are helping reduce food waste and support your community:</p>
            
            <div class="impact-grid">
                <div class="impact-item">
                    <div class="impact-value"><%= dreamDrops.size() * 8 %></div>
                    <div class="impact-label">Meals Provided</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value"><%= dreamDrops.size() * 5 %>kg</div>
                    <div class="impact-label">Food Waste Prevented</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value"><%= completedCount * 3 %></div>
                    <div class="impact-label">Families Helped</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value"><%= dreamDrops.size() * 12 %>kg</div>
                    <div class="impact-label">CO₂ Emissions Saved</div>
                </div>
            </div>
        </section>

        <div class="footer">
            <p>LeftoverShare DreamDrops © 2023 | Making scheduled food donations effortless</p>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Add animation to elements
            const animatedElements = document.querySelectorAll('.animated');
            animatedElements.forEach((element, index) => {
                element.style.opacity = 0;
                element.style.transform = 'translateY(20px)';
                
                setTimeout(() => {
                    element.style.opacity = 1;
                    element.style.transform = 'translateY(0)';
                }, index * 200);
            });
            
            // Filter functionality
            document.querySelectorAll('.filter-option').forEach(option => {
                option.addEventListener('click', function() {
                    // Update active filter
                    document.querySelectorAll('.filter-option').forEach(opt => {
                        opt.classList.remove('active');
                    });
                    this.classList.add('active');
                    
                    const filter = this.getAttribute('data-filter');
                    const rows = document.querySelectorAll('.dreamdrop-row');
                    
                    rows.forEach(row => {
                        if (filter === 'all' || row.getAttribute('data-status') === filter) {
                            row.style.display = '';
                        } else {
                            row.style.display = 'none';
                        }
                    });
                });
            });
            
            // Add hover effects to table rows
            const tableRows = document.querySelectorAll('.dreamdrops-table tr');
            tableRows.forEach(row => {
                row.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateX(5px)';
                    this.style.transition = 'transform 0.3s ease';
                });
                
                row.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateX(0)';
                });
            });
        });
    </script>
</body>
</html>