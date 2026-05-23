<%@ page import="java.sql.*,com.leftovershare.utill.DBUtil" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%
    String donor = (String) session.getAttribute("username");
    if (donor == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    Connection conn = DBUtil.getConnection();
    PreparedStatement stmt = conn.prepareStatement(
        "SELECT food_name, quantity, location, expiry_time, status, accepted_by FROM donations WHERE donor_username = ?"
    );
    stmt.setString(1, donor);
    ResultSet rs = stmt.executeQuery();
    
    // Count donations by status for stats
    int totalDonations = 0;
    int pendingCount = 0;
    int acceptedCount = 0;
    int declinedCount = 0;
    
    // Store donations for display
    java.util.List<String[]> donations = new java.util.ArrayList<>();
    
    while (rs.next()) {
        totalDonations++;
        String status = rs.getString("status");
        String acceptedBy = rs.getString("accepted_by");
        
        if ("Available".equalsIgnoreCase(status)) {
            pendingCount++;
        } else if ("Claimed".equalsIgnoreCase(status) && acceptedBy != null) {
            acceptedCount++;
        } else if ("Declined".equalsIgnoreCase(status)) {
            declinedCount++;
        }
        
        // Store donation data
        String[] donation = {
            rs.getString("food_name"),
            rs.getString("quantity"),
            rs.getString("location"),
            rs.getString("expiry_time"),
            status,
            acceptedBy
        };
        donations.add(donation);
    }
    
    rs.close();
    stmt.close();
    conn.close();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your Donation Status - LeftoverShare</title>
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
            --gradient-success: linear-gradient(135deg, #4CAF50, #8BC34A);
            --gradient-warning: linear-gradient(135deg, #FF9800, #FFB74D);
            --gradient-danger: linear-gradient(135deg, #F44336, #EF5350);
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
            color: var(--secondary);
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
            background: var(--gradient-primary);
        }

        .stat-icon.pending {
            background: var(--gradient-warning);
        }

        .stat-icon.accepted {
            background: var(--gradient-success);
        }

        .stat-icon.declined {
            background: var(--gradient-danger);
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

        /* Donations Table */
        .table-section {
            background: var(--white);
            border-radius: 15px;
            box-shadow: var(--shadow);
            overflow: hidden;
            margin-bottom: 2rem;
        }

        .section-header {
            background: var(--gradient-primary);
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

        .donations-table {
            width: 100%;
            border-collapse: collapse;
        }

        .donations-table th {
            background-color: var(--primary-light);
            color: var(--white);
            font-weight: 600;
            text-align: left;
            padding: 1.2rem 1rem;
            border-bottom: 2px solid var(--primary);
        }

        .donations-table td {
            padding: 1rem;
            border-bottom: 1px solid #eee;
            vertical-align: middle;
        }

        .donations-table tr:hover {
            background-color: rgba(76, 175, 80, 0.05);
        }

        .food-name {
            font-weight: 600;
            color: var(--primary-dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .food-icon {
            color: var(--secondary);
        }

        .quantity {
            font-weight: 500;
        }

        .location {
            color: var(--text-light);
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .expiry-time {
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

        .status-accepted {
            background: rgba(76, 175, 80, 0.1);
            color: var(--primary);
        }

        .status-declined {
            background: rgba(244, 67, 54, 0.1);
            color: var(--accent);
        }

        .accepted-by {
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
            color: #ddd;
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
            background: var(--primary-light);
            border-radius: 10px;
            color: var(--white);
            transition: var(--transition);
        }

        .impact-item:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(76, 175, 80, 0.3);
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

        /* Footer */
        .footer {
            text-align: center;
            color: var(--text-light);
            margin-top: 3rem;
            padding-top: 2rem;
            border-top: 1px solid #ddd;
            font-size: 0.9rem;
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
            
            .donations-table th,
            .donations-table td {
                padding: 0.8rem 0.5rem;
            }
            
            .impact-grid {
                grid-template-columns: repeat(2, 1fr);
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
                    <%= donor != null ? donor.substring(0, 1).toUpperCase() : "U" %>
                </div>
                <div class="user-details">
                    <div class="user-name"><%= donor %></div>
                    <div class="user-role">Food Donor</div>
                </div>
            </div>
        </div>
    </header>

    <!-- Main Content -->
    <div class="main-container">
        <!-- Page Header -->
        <div class="page-header animated">
            <h1 class="page-title">
                <i class="fas fa-donate"></i> Your Donation Status
            </h1>
            <div class="page-actions">
                <a href="userDashboard.jsp" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <a href="donateFood.jsp" class="btn btn-primary">
                    <i class="fas fa-plus"></i> New Donation
                </a>
            </div>
        </div>

        <!-- Stats Section -->
        <div class="stats-section">
            <div class="stat-card animated delay-1">
                <div class="stat-icon total">
                    <i class="fas fa-box-open"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= totalDonations %></div>
                    <div class="stat-label">Total Donations</div>
                </div>
            </div>
            
            <div class="stat-card animated delay-1">
                <div class="stat-icon pending">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= pendingCount %></div>
                    <div class="stat-label">Pending Acceptance</div>
                </div>
            </div>
            
            <div class="stat-card animated delay-2">
                <div class="stat-icon accepted">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= acceptedCount %></div>
                    <div class="stat-label">Accepted</div>
                </div>
            </div>
            
            <div class="stat-card animated delay-2">
                <div class="stat-icon declined">
                    <i class="fas fa-times-circle"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= declinedCount %></div>
                    <div class="stat-label">Declined</div>
                </div>
            </div>
        </div>

        <!-- Donations Table -->
        <section class="table-section animated delay-1">
            <div class="section-header">
                <i class="fas fa-list-alt"></i>
                <h2>Your Donation History</h2>
            </div>
            
            <div class="table-container">
                <% if (donations.isEmpty()) { %>
                    <div class="empty-state">
                        <div class="empty-icon">
                            <i class="fas fa-inbox"></i>
                        </div>
                        <h3 class="empty-title">No Donations Yet</h3>
                        <p class="empty-description">You haven't made any food donations yet. Start making a difference today!</p>
                        <a href="donateFood.jsp" class="btn btn-primary">
                            <i class="fas fa-plus"></i> Make Your First Donation
                        </a>
                    </div>
                <% } else { %>
                    <table class="donations-table">
                        <thead>
                            <tr>
                                <th>Food Item</th>
                                <th>Quantity</th>
                                <th>Location</th>
                                <th>Expiry Time</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (String[] donation : donations) { 
                                String status = donation[4];
                                String acceptedBy = donation[5];
                                String statusClass = "";
                                String statusText = "";
                                
                                if ("Available".equalsIgnoreCase(status)) {
                                    statusClass = "status-pending";
                                    statusText = "Pending Acceptance";
                                } else if ("Claimed".equalsIgnoreCase(status) && acceptedBy != null) {
                                    statusClass = "status-accepted";
                                    statusText = "Accepted by " + acceptedBy + " ✓";
                                } else if ("Declined".equalsIgnoreCase(status)) {
                                    statusClass = "status-declined";
                                    statusText = "Declined ✗";
                                } else {
                                    statusClass = "status-pending";
                                    statusText = status;
                                }
                            %>
                                <tr>
                                    <td>
                                        <div class="food-name">
                                            <i class="fas fa-utensils food-icon"></i>
                                            <%= donation[0] %>
                                        </div>
                                    </td>
                                    <td class="quantity"><%= donation[1] %></td>
                                    <td>
                                        <div class="location">
                                            <i class="fas fa-map-marker-alt"></i>
                                            <%= donation[2] %>
                                        </div>
                                    </td>
                                    <td class="expiry-time"><%= donation[3] %></td>
                                    <td>
                                        <span class="status-badge <%= statusClass %>"><%= statusText %></span>
                                        <% if ("Claimed".equalsIgnoreCase(status) && acceptedBy != null) { %>
                                            <div class="accepted-by">
                                                <i class="fas fa-user-check"></i> <%= acceptedBy %>
                                            </div>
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
                <i class="fas fa-chart-line"></i> Your Impact
            </h2>
            <p>Your donations are making a real difference in the community. Here's what you've achieved:</p>
            
            <div class="impact-grid">
                <div class="impact-item">
                    <div class="impact-value"><%= totalDonations * 5 %></div>
                    <div class="impact-label">Meals Provided</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value"><%= totalDonations * 3 %>kg</div>
                    <div class="impact-label">Food Waste Prevented</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value"><%= acceptedCount * 2 %></div>
                    <div class="impact-label">Families Helped</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value"><%= totalDonations * 10 %>kg</div>
                    <div class="impact-label">CO₂ Emissions Saved</div>
                </div>
            </div>
        </section>

        <div class="footer">
            <p>LeftoverShare Donation Portal © 2023 | Thank you for helping reduce food waste</p>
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
            
            // Add hover effects to table rows
            const tableRows = document.querySelectorAll('.donations-table tr');
            tableRows.forEach(row => {
                row.addEventListener('mouseenter', function() {
                    this.style.transform = 'translateX(5px)';
                });
                
                row.addEventListener('mouseleave', function() {
                    this.style.transform = 'translateX(0)';
                });
            });
        });
    </script>
</body>
</html>