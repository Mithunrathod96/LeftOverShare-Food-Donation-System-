<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>

<%@ page session="true" %>
<%
    String admin = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");

    if (admin == null || !"admin".equals(role)) {
        response.sendRedirect("index.jsp");
        return;
    }

    Connection conn = DBUtil.getConnection();
    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery("SELECT * FROM donations ORDER BY expiry_time DESC");
    
    // Get counts for dashboard stats
    Statement countStmt = conn.createStatement();
    ResultSet countRs = countStmt.executeQuery("SELECT status, COUNT(*) as count FROM donations GROUP BY status");
    
    int pendingCount = 0;
    int claimedCount = 0;
    int completedCount = 0;
    int expiredCount = 0;
    
    while (countRs.next()) {
        String status = countRs.getString("status");
        int count = countRs.getInt("count");
        
        if ("pending".equals(status)) {
            pendingCount = count;
        } else if ("claimed".equals(status)) {
            claimedCount = count;
        } else if ("completed".equals(status)) {
            completedCount = count;
        } else if ("expired".equals(status)) {
            expiredCount = count;
        }
    }
    
    // Get total users count
    ResultSet userRs = countStmt.executeQuery("SELECT COUNT(*) as total FROM users WHERE role != 'admin'");
    userRs.next();
    int totalUsers = userRs.getInt("total");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - CareBites</title>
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

        /* Sidebar Styles */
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

        /* Dashboard Stats */
        .stats-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--white);
            border-radius: 10px;
            padding: 1.5rem;
            box-shadow: var(--shadow);
            display: flex;
            align-items: center;
            gap: 1rem;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: var(--white);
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

        .stat-icon.expired {
            background: linear-gradient(135deg, #F44336, #FF5722);
        }

        .stat-icon.users {
            background: linear-gradient(135deg, #2196F3, #03A9F4);
        }

        .stat-info {
            flex: 1;
        }

        .stat-number {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2rem;
            color: var(--primary-dark);
            line-height: 1;
        }

        .stat-label {
            font-size: 0.9rem;
            color: var(--text-light);
        }

        /* Table Styles */
        .table-container {
            background: var(--white);
            border-radius: 10px;
            box-shadow: var(--shadow);
            overflow: hidden;
            margin-bottom: 2rem;
        }

        .table-header {
            padding: 1.5rem;
            border-bottom: 1px solid var(--gray-light);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .table-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.3rem;
            color: var(--primary-dark);
        }

        .table-actions {
            display: flex;
            gap: 1rem;
        }

        .btn {
            padding: 0.5rem 1rem;
            border-radius: 5px;
            font-weight: 500;
            font-size: 0.9rem;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            outline: none;
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }

        .btn-primary {
            background: var(--gradient-primary);
            color: var(--white);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(46, 125, 50, 0.3);
        }

        .btn-secondary {
            background: var(--gray-light);
            color: var(--text-dark);
        }

        .btn-secondary:hover {
            background: #e0e0e0;
        }

        .btn-danger {
            background: var(--accent);
            color: var(--white);
        }

        .btn-danger:hover {
            background: #d32f2f;
            transform: translateY(-2px);
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th {
            background: rgba(46, 125, 50, 0.1);
            padding: 1rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-dark);
            border-bottom: 1px solid var(--gray-light);
        }

        td {
            padding: 1rem;
            border-bottom: 1px solid var(--gray-light);
        }

        tr:hover {
            background: rgba(46, 125, 50, 0.03);
        }

        .status-badge {
            padding: 0.3rem 0.8rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 500;
            text-transform: uppercase;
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

        .status-expired {
            background: rgba(244, 67, 54, 0.1);
            color: var(--accent);
        }

        .action-buttons {
            display: flex;
            gap: 0.5rem;
        }

        /* Filter Section */
        .filter-section {
            background: var(--white);
            border-radius: 10px;
            box-shadow: var(--shadow);
            padding: 1.5rem;
            margin-bottom: 2rem;
        }

        .filter-title {
            font-weight: 600;
            margin-bottom: 1rem;
            color: var(--primary-dark);
        }

        .filter-options {
            display: flex;
            gap: 1rem;
            flex-wrap: wrap;
        }

        .filter-option {
            padding: 0.5rem 1rem;
            background: var(--gray-light);
            border-radius: 20px;
            cursor: pointer;
            transition: var(--transition);
        }

        .filter-option:hover {
            background: #e0e0e0;
        }

        .filter-option.active {
            background: var(--gradient-primary);
            color: var(--white);
        }

        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }

        .modal-content {
            background: var(--white);
            border-radius: 10px;
            width: 90%;
            max-width: 500px;
            padding: 2rem;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--gray-light);
        }

        .modal-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.3rem;
            color: var(--primary-dark);
        }

        .close-modal {
            background: none;
            border: none;
            font-size: 1.5rem;
            cursor: pointer;
            color: var(--text-light);
        }

        .modal-body {
            margin-bottom: 1.5rem;
        }

        .modal-footer {
            display: flex;
            justify-content: flex-end;
            gap: 1rem;
        }

        /* Responsive Styles */
        @media (max-width: 992px) {
            .sidebar {
                width: 70px;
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
                padding: 1rem;
            }
            
            .menu-item i {
                font-size: 1.2rem;
            }
        }

        @media (max-width: 768px) {
            .stats-container {
                grid-template-columns: 1fr;
            }
            
            .table-header {
                flex-direction: column;
                gap: 1rem;
                align-items: flex-start;
            }
            
            .table-actions {
                width: 100%;
                justify-content: space-between;
            }
            
            table {
                display: block;
                overflow-x: auto;
            }
        }

        @media (max-width: 576px) {
            .main-content {
                padding: 1rem;
            }
            
            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .filter-options {
                flex-direction: column;
            }
            
            .action-buttons {
                flex-direction: column;
            }
        }

        /* Animation Keyframes */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .animated {
            animation: fadeIn 0.5s ease forwards;
        }

        /* Loading Animation */
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid rgba(255,255,255,.3);
            border-radius: 50%;
            border-top-color: #fff;
            animation: spin 1s ease-in-out infinite;
            margin-right: 10px;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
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
                <a href="adminDashboard.jsp" class="menu-item active">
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
                <a href="settings.jsp" class="menu-item">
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
                <h1 class="header-title">Admin Dashboard</h1>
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

            <!-- Dashboard Stats -->
            <div class="stats-container">
                <div class="stat-card animated">
                    <div class="stat-icon pending">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-number"><%= pendingCount %></div>
                        <div class="stat-label">Pending Donations</div>
                    </div>
                </div>
                
                <div class="stat-card animated delay-1">
                    <div class="stat-icon claimed">
                        <i class="fas fa-hand-holding-heart"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-number"><%= claimedCount %></div>
                        <div class="stat-label">Claimed Donations</div>
                    </div>
                </div>
                
                <div class="stat-card animated delay-2">
                    <div class="stat-icon completed">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-number"><%= completedCount %></div>
                        <div class="stat-label">Completed</div>
                    </div>
                </div>
                
                <div class="stat-card animated delay-3">
                    <div class="stat-icon expired">
                        <i class="fas fa-exclamation-triangle"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-number"><%= expiredCount %></div>
                        <div class="stat-label">Expired</div>
                    </div>
                </div>
                
                <div class="stat-card animated delay-3">
                    <div class="stat-icon users">
                        <i class="fas fa-user-friends"></i>
                    </div>
                    <div class="stat-info">
                        <div class="stat-number"><%= totalUsers %></div>
                        <div class="stat-label">Total Users</div>
                    </div>
                </div>
            </div>

            <!-- Filter Section -->
            <div class="filter-section">
                <div class="filter-title">Filter Donations</div>
                <div class="filter-options">
                    <div class="filter-option active" data-filter="all">All</div>
                    <div class="filter-option" data-filter="pending">Pending</div>
                    <div class="filter-option" data-filter="claimed">Claimed</div>
                    <div class="filter-option" data-filter="completed">Completed</div>
                    <div class="filter-option" data-filter="expired">Expired</div>
                </div>
            </div>

            <!-- Donations Table -->
            <div class="table-container">
                <div class="table-header">
                    <h2 class="table-title">All Donations</h2>
                    <div class="table-actions">
                        <button class="btn btn-primary" id="refreshBtn">
                            <i class="fas fa-sync-alt"></i> Refresh
                        </button>
                        <button class="btn btn-secondary" id="exportBtn">
                            <i class="fas fa-download"></i> Export
                        </button>
                    </div>
                </div>
                
                <table>
                    <thead>
                        <tr>
                            <th>Donor</th>
                            <th>Food</th>
                            <th>Qty</th>
                            <th>Location</th>
                            <th>Expiry Time</th>
                            <th>Status</th>
                            <th>Claimed By</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            while (rs.next()) {
                                String status = rs.getString("status");
                                String statusClass = "status-" + status;
                                String claimedBy = rs.getString("accepted_by");
                                if (claimedBy == null) claimedBy = "-";
                        %>
                        <tr class="donation-row" data-status="<%= status %>">
                            <td><%= rs.getString("donor_username") %></td>
                            <td><%= rs.getString("food_name") %></td>
                            <td><%= rs.getString("quantity") %></td>
                            <td><%= rs.getString("location") %></td>
                            <td><%= rs.getTimestamp("expiry_time") %></td>
                            <td>
                                <span class="status-badge <%= statusClass %>"><%= status %></span>
                            </td>
                            <td><%= claimedBy %></td>
                            <td>
                                <div class="action-buttons">
                                    <form method="post" action="DeleteDonationServlet" class="delete-form">
                                        <input type="hidden" name="donationId" value="<%= rs.getInt("id") %>">
                                        <button type="submit" class="btn btn-danger">
                                            <i class="fas fa-trash"></i> Delete
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%
                            }
                            rs.close();
                            stmt.close();
                            conn.close();
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div class="modal" id="deleteModal">
        <div class="modal-content">
            <div class="modal-header">
                <h3 class="modal-title">Confirm Deletion</h3>
                <button class="close-modal">&times;</button>
            </div>
            <div class="modal-body">
                <p>Are you sure you want to delete this donation? This action cannot be undone.</p>
            </div>
            <div class="modal-footer">
                <button class="btn btn-secondary" id="cancelDelete">Cancel</button>
                <button class="btn btn-danger" id="confirmDelete">Delete</button>
            </div>
        </div>
    </div>

    <script>
        // Filter functionality
        document.querySelectorAll('.filter-option').forEach(option => {
            option.addEventListener('click', function() {
                // Update active filter
                document.querySelectorAll('.filter-option').forEach(opt => {
                    opt.classList.remove('active');
                });
                this.classList.add('active');
                
                const filter = this.getAttribute('data-filter');
                const rows = document.querySelectorAll('.donation-row');
                
                rows.forEach(row => {
                    if (filter === 'all' || row.getAttribute('data-status') === filter) {
                        row.style.display = '';
                    } else {
                        row.style.display = 'none';
                    }
                });
            });
        });
        
        // Delete confirmation modal
        document.querySelectorAll('.delete-form').forEach(form => {
            form.addEventListener('submit', function(e) {
                e.preventDefault();
                
                const modal = document.getElementById('deleteModal');
                modal.style.display = 'flex';
                
                // Set up confirm delete
                document.getElementById('confirmDelete').onclick = () => {
                    // Show loading state
                    const btn = form.querySelector('button');
                    const originalText = btn.innerHTML;
                    btn.innerHTML = '<span class="loading"></span> Deleting...';
                    btn.disabled = true;
                    
                    // Submit the form
                    form.submit();
                };
                
                // Set up cancel
                document.getElementById('cancelDelete').onclick = () => {
                    modal.style.display = 'none';
                };
                
                // Close modal when clicking X or outside
                document.querySelector('.close-modal').onclick = () => {
                    modal.style.display = 'none';
                };
                
                window.onclick = (event) => {
                    if (event.target === modal) {
                        modal.style.display = 'none';
                    }
                };
            });
        });
        
        // Refresh button
        document.getElementById('refreshBtn').addEventListener('click', function() {
            const btn = this;
            const originalText = btn.innerHTML;
            btn.innerHTML = '<span class="loading"></span> Refreshing...';
            btn.disabled = true;
            
            setTimeout(() => {
                location.reload();
            }, 1000);
        });
        
        // Export button (placeholder functionality)
        document.getElementById('exportBtn').addEventListener('click', function() {
            alert('Export functionality would be implemented here. This could generate a CSV or PDF report.');
        });
        
        // Responsive sidebar toggle for mobile
        if (window.innerWidth <= 992) {
            document.querySelector('.sidebar').addEventListener('click', function() {
                this.classList.toggle('expanded');
                
                if (this.classList.contains('expanded')) {
                    this.style.width = '250px';
                    document.querySelector('.main-content').style.marginLeft = '250px';
                    
                    // Show text
                    document.querySelectorAll('.menu-item span').forEach(span => {
                        span.style.display = 'inline';
                    });
                    
                    document.querySelector('.logo-text').style.display = 'block';
                } else {
                    this.style.width = '70px';
                    document.querySelector('.main-content').style.marginLeft = '70px';
                    
                    // Hide text
                    document.querySelectorAll('.menu-item span').forEach(span => {
                        span.style.display = 'none';
                    });
                    
                    document.querySelector('.logo-text').style.display = 'none';
                }
            });
        }
        
        // Animation on page load
        document.addEventListener('DOMContentLoaded', function() {
            const animatedElements = document.querySelectorAll('.animated');
            
            animatedElements.forEach((element, index) => {
                element.style.opacity = 0;
                element.style.transform = 'translateY(20px)';
                
                setTimeout(() => {
                    element.style.opacity = 1;
                    element.style.transform = 'translateY(0)';
                }, index * 100);
            });
        });
    </script>
</body>
</html>