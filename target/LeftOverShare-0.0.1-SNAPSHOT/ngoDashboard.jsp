<%@ page import="java.sql.*, javax.sql.*, java.util.*, java.time.*, java.time.temporal.ChronoUnit,com.leftovershare.utill.DBUtil,com.leftovershare.model.DreamDrop" %>
<%@ page session="true" %>
<%@ page import="com.leftovershare.websocket.ChatServer" %>
<%@ page import="java.sql.*, com.leftovershare.utill.DBUtil" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ngoName = (String) session.getAttribute("username");
    String deliveryUsername = (String) request.getAttribute("deliveryUsername");
    if (ngoName == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    Connection conn = DBUtil.getConnection();

    String sql = "SELECT d.id, d.food_name, d.quantity, d.location, d.expiry_time, d.donor_username, " +
                 "u.name AS donorName, u.email AS donorEmail, u.phone AS donorPhone, u.address AS donorAddress " +
                 "FROM donations d " +
                 "JOIN users u ON d.donor_username = u.username " +
                 "WHERE d.status = 'Available'";
    PreparedStatement stmt = conn.prepareStatement(sql);
    ResultSet rs = stmt.executeQuery();
%>
<%
    String ngoUsername = (String) session.getAttribute("username");

    int acceptedCount = 0;
    int declinedCount = 0;
    int pendingCount = 0;
    int totalCount = 0;

    try (Connection con = DBUtil.getConnection()) {
        // Accepted by NGO
        PreparedStatement psAccepted = con.prepareStatement(
            "SELECT COUNT(*) FROM donations WHERE accepted_by=? AND status='ACCEPTED_BY_NGO'"
        );
        psAccepted.setString(1, ngoUsername);
        ResultSet rsAccepted = psAccepted.executeQuery();
        if (rsAccepted.next()) acceptedCount = rsAccepted.getInt(1);
        rsAccepted.close(); psAccepted.close();

        // Declined by NGO
        PreparedStatement psDeclined = con.prepareStatement(
            "SELECT COUNT(*) FROM donations WHERE accepted_by=? AND status='DECLINED'"
        );
        psDeclined.setString(1, ngoUsername);
        ResultSet rsDeclined = psDeclined.executeQuery();
        if (rsDeclined.next()) declinedCount = rsDeclined.getInt(1);
        rsDeclined.close(); psDeclined.close();

        // Still Available (Pending decision)
        PreparedStatement psPending = con.prepareStatement(
            "SELECT COUNT(*) FROM donations WHERE accepted_by=? AND status='Available'"
        );
        psPending.setString(1, ngoUsername);
        ResultSet rsPending = psPending.executeQuery();
        if (rsPending.next()) pendingCount = rsPending.getInt(1);
        rsPending.close(); psPending.close();
        
        totalCount = acceptedCount + declinedCount + pendingCount;
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>NGO Dashboard - CareBites</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <a href="LoadReviewsServlet">My Reviews</a>
    
    
    <style>
        :root {
            --primary: #4CAF50;
            --primary-light: #E8F5E9;
            --primary-dark: #388E3C;
            --secondary: #2196F3;
            --secondary-light: #E3F2FD;
            --secondary-dark: #1976D2;
            --accent: #FF9800;
            --accent-light: #FFF3E0;
            --danger: #F44336;
            --danger-light: #FFEBEE;
            --warning: #FFC107;
            --success: #4CAF50;
            --info: #2196F3;
            --light: #f8f9fa;
            --dark: #343a40;
            --gray: #6c757d;
            --gray-light: #e9ecef;
            --border-radius: 12px;
            --border-radius-sm: 8px;
            --box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            --box-shadow-lg: 0 8px 30px rgba(0, 0, 0, 0.12);
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: #f8fafc;
            color: #334155;
            line-height: 1.6;
        }

        .container {
            width: 100%;
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Header Styles */
        header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 1rem 0;
            box-shadow: var(--box-shadow);
            position: sticky;
            top: 0;
            z-index: 100;
        }

        .header-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .logo i {
            font-size: 2rem;
        }

        .logo h1 {
            font-size: 1.6rem;
            font-weight: 600;
        }

        .user-actions {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .welcome-text {
            font-size: 1rem;
            background: rgba(255, 255, 255, 0.15);
            padding: 8px 16px;
            border-radius: 50px;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            border-radius: var(--border-radius-sm);
            text-decoration: none;
            font-weight: 500;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            font-size: 0.95rem;
        }

        .btn-sm {
            padding: 8px 16px;
            font-size: 0.85rem;
        }

        .btn-primary {
            background-color: var(--primary);
            color: white;
        }

        .btn-primary:hover {
            background-color: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
        }

        .btn-danger {
            background-color: var(--danger);
            color: white;
        }

        .btn-danger:hover {
            background-color: #d32f2f;
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
        }

        .btn-secondary {
            background-color: var(--secondary);
            color: white;
        }

        .btn-secondary:hover {
            background-color: var(--secondary-dark);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
        }

        .btn-outline {
            background-color: transparent;
            border: 1px solid currentColor;
        }

        .btn-outline-primary {
            color: var(--primary);
            border-color: var(--primary);
        }

        .btn-outline-primary:hover {
            background-color: var(--primary);
            color: white;
        }

        /* Alert Banner */
        #expiryAlert {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            background: var(--warning);
            color: #333;
            text-align: center;
            padding: 1rem;
            font-weight: 600;
            z-index: 1000;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }

        /* Dashboard Sections */
        .dashboard {
            padding: 2.5rem 0;
        }

        .section-title {
            margin-bottom: 1.8rem;
            padding-bottom: 0.8rem;
            border-bottom: 2px solid var(--gray-light);
            color: var(--dark);
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 1.4rem;
        }

        .section-title i {
            font-size: 1.6rem;
            color: var(--primary);
        }

        /* Analytics Section */
        .analytics-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2.5rem;
        }

        .analytics-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 1.5rem;
            display: flex;
            flex-direction: column;
            align-items: center;
            text-align: center;
            transition: var(--transition);
        }

        .analytics-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--box-shadow-hover);
        }

        .chart-container {
            position: relative;
            width: 180px;
            height: 180px;
            margin: 1rem 0;
        }

        .analytics-info {
            margin-top: 1rem;
        }

        .analytics-number {
            font-size: 2.2rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }

        .analytics-label {
            font-size: 1.1rem;
            color: var(--gray);
            font-weight: 500;
        }
        /* Cards */
        .card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            margin-bottom: 2rem;
            overflow: hidden;
            transition: var(--transition);
        }

        .card:hover {
            transform: translateY(-3px);
            box-shadow: var(--box-shadow-lg);
        }

        .card-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 1.2rem 1.5rem;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .card-body {
            padding: 1.8rem;
        }

        /* Tables */
        .table-responsive {
            overflow-x: auto;
            border-radius: var(--border-radius-sm);
            box-shadow: 0 0 0 1px var(--gray-light);
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 1.2rem;
            text-align: left;
            border-bottom: 1px solid var(--gray-light);
        }

        th {
            background-color: var(--light);
            font-weight: 600;
            color: var(--dark);
            position: sticky;
            top: 0;
        }

        tr:hover {
            background-color: rgba(76, 175, 80, 0.05);
        }

        /* Status indicators */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 0.4rem 0.8rem;
            border-radius: 50px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        .status-expiring {
            background-color: #fff0e0;
            color: var(--accent);
        }

        .status-available {
            background-color: var(--primary-light);
            color: var(--primary);
        }

        /* Countdown timer */
        .countdown {
            font-family: 'Courier New', monospace;
            font-weight: bold;
            color: var(--dark);
            font-size: 0.9rem;
        }

        .countdown.expiring {
            color: var(--warning);
            animation: pulse 1.5s infinite;
        }

        @keyframes pulse {
            0% { opacity: 1; }
            50% { opacity: 0.6; }
            100% { opacity: 1; }
        }

        /* Forms */
        .form-inline {
            display: flex;
            gap: 0.6rem;
        }

        /* DreamDrop Cards */
        .dreamdrops-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 1.8rem;
        }

        .dreamdrop-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            transition: var(--transition);
            border-left: 5px solid var(--secondary);
        }

        .dreamdrop-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--box-shadow-lg);
        }

        .dreamdrop-header {
            padding: 1.2rem;
            background-color: var(--secondary-light);
            border-bottom: 1px solid var(--gray-light);
        }

        .dreamdrop-body {
            padding: 1.5rem;
        }

        .dreamdrop-footer {
            padding: 1.2rem;
            background-color: var(--light);
            border-top: 1px solid var(--gray-light);
            text-align: center;
        }

        .alert-tag {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 0.4rem 0.8rem;
            border-radius: 50px;
            font-size: 0.8rem;
            font-weight: 600;
            margin-top: 0.8rem;
        }

        .alert-today {
            background-color: #ffecb3;
            color: #f57c00;
        }

        .alert-tomorrow {
            background-color: #ffcdd2;
            color: var(--danger);
        }

        /* Badge styles */
        .badge {
            display: inline-block;
            padding: 0.35em 0.65em;
            font-size: 0.75em;
            font-weight: 700;
            line-height: 1;
            text-align: center;
            white-space: nowrap;
            vertical-align: baseline;
            border-radius: 0.375rem;
        }

        .bg-success {
            background-color: var(--success) !important;
        }

        .bg-danger {
            background-color: var(--danger) !important;
        }

        .bg-warning {
            background-color: var(--warning) !important;
            color: #000 !important;
        }

        /* Empty state */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            color: var(--gray);
        }

        .empty-state i {
            font-size: 3.5rem;
            margin-bottom: 1.2rem;
            color: var(--gray-light);
        }

        .empty-state h3 {
            font-size: 1.4rem;
            margin-bottom: 0.8rem;
        }

        /* Footer */
        footer {
            background-color: var(--dark);
            color: white;
            text-align: center;
            padding: 2rem 0;
            margin-top: 3rem;
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .dreamdrops-grid {
                grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            }
        }

        @media (max-width: 992px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .header-content {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
            }
            
            .user-actions {
                width: 100%;
                justify-content: center;
            }
        }

        @media (max-width: 768px) {
            .dashboard {
                padding: 1.5rem 0;
            }
            
            .section-title {
                font-size: 1.2rem;
            }
            
            table {
                font-size: 0.9rem;
            }
            
            th, td {
                padding: 0.9rem 0.6rem;
            }
            
            .form-inline {
                flex-direction: column;
                gap: 0.5rem;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
            
            .stat-card {
                flex-direction: column;
                text-align: center;
            }
        }

        @media (max-width: 576px) {
            .dreamdrops-grid {
                grid-template-columns: 1fr;
            }
            
            .logo h1 {
                font-size: 1.3rem;
            }
            
            .welcome-text {
                font-size: 0.9rem;
            }
            
            .card-body {
                padding: 1.2rem;
            }
        }

        /* Custom scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 10px;
        }

        ::-webkit-scrollbar-thumb {
            background: #c1c1c1;
            border-radius: 10px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: #a8a8a8;
        }

        /* Animation for cards */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .card, .stat-card, .dreamdrop-card {
            animation: fadeIn 0.5s ease;
        }

        /* Chat section specific styles */
        .chat-table {
            width: 100%;
        }
        
        .chat-table th, .chat-table td {
            vertical-align: middle;
        }
        
        .online-indicator {
            display: inline-block;
            width: 10px;
            height: 10px;
            border-radius: 50%;
            margin-right: 5px;
        }
        
        .online {
            background-color: var(--success);
        }
        
        .offline {
            background-color: var(--danger);
        }
        
        .notification-badge {
            position: absolute;
            top: -8px;
            right: -8px;
            background-color: var(--danger);
            color: white;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.7rem;
            font-weight: bold;
        }
    </style>
    <script>
        function countdown(expiryTime, elementId) {
            let countDownDate = new Date(expiryTime).getTime();
            let x = setInterval(function () {
                let now = new Date().getTime();
                let distance = countDownDate - now;
                if (distance < 0) {
                    document.getElementById(elementId).innerHTML = "Expired";
                    const row = document.getElementById(elementId).closest('tr');
                    const acceptBtn = row.querySelector('input[value="Accept"]');
                    if (acceptBtn) {
                        acceptBtn.disabled = true;
                        acceptBtn.style.backgroundColor = '#ccc';
                        acceptBtn.style.cursor = 'not-allowed';
                    }
                    clearInterval(x);
                } else {
                    let hours = Math.floor((distance % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
                    let minutes = Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60));
                    let seconds = Math.floor((distance % (1000 * 60)) / 1000);
                    document.getElementById(elementId).innerHTML = hours + "h " + minutes + "m " + seconds + "s ";
                    
                    // Add expiring class if less than 1 hour remaining //
                    if (hours === 0 && minutes < 60) {
                        document.getElementById(elementId).classList.add('expiring');
                    }
                }
            }, 1000);
        }

        let donationExpiries = [];
        function checkExpiries() {
            const now = new Date();
            const alertBanner = document.getElementById('expiryAlert');
            const expiringSoon = donationExpiries.some(expiry => {
                const diff = (expiry.getTime() - now.getTime()) / 60000;
                return diff <= 30 && diff > 0;
            });
            alertBanner.style.display = expiringSoon ? 'block' : 'none';
        }

        // Initialize analytics charts //
        function initCharts() {
            // Accepted donations chart //
            const acceptedCtx = document.getElementById('acceptedChart').getContext('2d');
            new Chart(acceptedCtx, {
                type: 'doughnut',
                data: {
                    datasets: [{
                        data: [<%= acceptedCount %>, <%= totalCount - acceptedCount %>],
                        backgroundColor: [
                            'rgba(76, 175, 80, 0.8)',
                            'rgba(76, 175, 80, 0.1)'
                        ],
                        borderColor: [
                            'rgba(76, 175, 80, 1)',
                            'rgba(76, 175, 80, 0.3)'
                        ],
                        borderWidth: 2
                    }]
                },
                options: {
                    cutout: '70%',
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            display: false
                        },
                        tooltip: {
                            enabled: false
                        }
                    }
                }
            });
            
            // Declined donations chart //
            const declinedCtx = document.getElementById('declinedChart').getContext('2d');
            new Chart(declinedCtx, {
                type: 'doughnut',
                data: {
                    datasets: [{
                        data: [<%= declinedCount %>, <%= totalCount - declinedCount %>],
                        backgroundColor: [
                            'rgba(244, 67, 54, 0.8)',
                            'rgba(244, 67, 54, 0.1)'
                        ],
                        borderColor: [
                            'rgba(244, 67, 54, 1)',
                            'rgba(244, 67, 54, 0.3)'
                        ],
                        borderWidth: 2
                    }]
                },
                options: {
                    cutout: '70%',
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            display: false
                        },
                        tooltip: {
                            enabled: false
                        }
                    }
                }
            });
            
            // Pending donations chart //
            const pendingCtx = document.getElementById('pendingChart').getContext('2d');
            new Chart(pendingCtx, {
                type: 'doughnut',
                data: {
                    datasets: [{
                        data: [<%= pendingCount %>, <%= totalCount - pendingCount %>],
                        backgroundColor: [
                            'rgba(255, 152, 0, 0.8)',
                            'rgba(255, 152, 0, 0.1)'
                        ],
                        borderColor: [
                            'rgba(255, 152, 0, 1)',
                            'rgba(255, 152, 0, 0.3)'
                        ],
                        borderWidth: 2
                    }]
                },
                options: {
                    cutout: '70%',
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            display: false
                        },
                        tooltip: {
                            enabled: false
                        }
                    }
                }
            });
        }

        document.addEventListener('DOMContentLoaded', function() {
            initCharts();
            setInterval(checkExpiries, 60000);
            checkExpiries();
        });
    </script>
    
</head>
<body>
    <!-- 🔔 Expiry alert banner -->
    <div id="expiryAlert">
        <i class="fas fa-exclamation-circle"></i> Some food donations are expiring in less than 30 minutes! Please act quickly.
    </div>

    <header>
        <div class="container">
            <div class="header-content">
                <div class="logo">
                    <i class="fas fa-hand-holding-heart"></i>
                    <h1>CareBites NGO Portal</h1>
                </div>
                <div class="user-actions">
                    <div class="welcome-text">Welcome, <strong><%= ngoName %></strong></div>
                    <form action="index.jsp" method="post">
                        <button type="submit" class="btn btn-danger">
                            <i class="fas fa-sign-out-alt"></i> Logout
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </header>

    <main class="dashboard">
        <div class="container">
            <!-- Analytics Section -->
            <section class="analytics-section">
                <h2 class="section-title">
                    <i class="fas fa-chart-pie"></i> Donation Analytics
                </h2>
                
                <div class="analytics-container">
                    <div class="analytics-card">
                        <div class="chart-container">
                            <canvas id="acceptedChart"></canvas>
                        </div>
                        <div class="analytics-info">
                            <div class="analytics-number" style="color: var(--primary);"><%= acceptedCount %></div>
                            <div class="analytics-label">Accepted Donations</div>
                        </div>
                    </div>
                    
                    <div class="analytics-card">
                        <div class="chart-container">
                            <canvas id="declinedChart"></canvas>
                        </div>
                        <div class="analytics-info">
                            <div class="analytics-number" style="color: var(--danger);"><%= declinedCount %></div>
                            <div class="analytics-label">Declined Donations</div>
                        </div>
                    </div>
                    
                    <div class="analytics-card">
                        <div class="chart-container">
                            <canvas id="pendingChart"></canvas>
                        </div>
                        <div class="analytics-info">
                            <div class="analytics-number" style="color: var(--warning);"><%= pendingCount %></div>
                            <div class="analytics-label">Pending Decisions</div>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Available Donations Section -->
            <section class="donations-section">
                <h2 class="section-title">
                    <i class="fas fa-utensils"></i> Available Donations
                </h2>
                
                <div class="card">
                    <div class="card-header">
                        <i class="fas fa-list"></i> Current Food Donations
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Donor</th>
                                        <th>Food Item</th>
                                        <th>Quantity</th>
                                        <th>Location</th>
                                        <th>Time Remaining</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                
                               <%
    int count = 0;
    StringBuilder expiryJSArray = new StringBuilder("[");
    while (rs.next()) {
        String donationId = rs.getString("id");
        String food = rs.getString("food_name");
        String quantity = rs.getString("quantity");
        String location = rs.getString("location");
        String expiryTime = rs.getString("expiry_time");
        String donorUsername = rs.getString("donor_username");

        String donorName = rs.getString("donorName");
        String donorEmail = rs.getString("donorEmail");
        String donorPhone = rs.getString("donorPhone");
        String donorAddress = rs.getString("donorAddress");

        expiryJSArray.append("\"").append(expiryTime).append("\",");
%>
                                    <tr>
                                        <td><%= donorName != null ? donorName : donorUsername %></td>
                                        <td><strong><%= food %></strong></td>
                                        <td><span class="status-badge status-available"><%= quantity %></span></td>
                                        <td><i class="fas fa-map-marker-alt"></i> <%= location %></td>
                                        <td>
                                            <span class="countdown" id="timer<%= count %>">Loading...</span>
                                            <span class="status-badge status-expiring">Expiring Soon</span>
                                        </td>
                                        <td>
                                            <form action="AcceptDonationServlet" method="post" class="form-inline">
                                                <input type="hidden" name="donationId" value="<%= donationId %>">
                                                <input type="hidden" name="donorName" value="<%= donorName != null ? donorName : "" %>">
                                                <input type="hidden" name="donorEmail" value="<%= donorEmail != null ? donorEmail : "" %>">
                                                <input type="hidden" name="donorPhone" value="<%= donorPhone != null ? donorPhone : "" %>">
                                                <input type="hidden" name="donorAddress" value="<%= donorAddress != null ? donorAddress : "" %>">
                                                <button type="submit" name="action" value="Accept" class="btn btn-primary btn-sm">
                                                    <i class="fas fa-check"></i> Accept
                                                </button>
                                                <button type="submit" name="action" value="Decline" class="btn btn-danger btn-sm">
                                                    <i class="fas fa-times"></i> Decline
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                    <script>countdown("<%= expiryTime %>", "timer<%= count %>");</script>
                                    
                                <%
                                        count++;
                                    }
                                    if (expiryJSArray.length() > 1) {
                                        expiryJSArray.setLength(expiryJSArray.length() - 1);
                                    }
                                    expiryJSArray.append("]");
                                    rs.close(); stmt.close(); conn.close();
                                    
                                    if (count == 0) {
                                %>
                                
                                    <tr>
                                        <td colspan="6">
                                            <div class="empty-state">
                                                <i class="fas fa-inbox"></i>
                                                <h3>No donations available</h3>
                                                <p>There are currently no food donations available for acceptance.</p>
                                            </div>
                                        </td>
                                    </tr>
                                <%
                                }
                                %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </section>
            
            <!-- Chat with Delivery Partners Section -->
            <section class="chat-section">
                <h2 class="section-title">
                    <i class="fas fa-comments"></i> Chat with Delivery Partners
                </h2>
                <div class="card">
                    <div class="card-header">
                        <i class="fas fa-truck"></i> Available Delivery Partners
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <%
                                Connection conChat = DBUtil.getConnection();
                                PreparedStatement psChat = conChat.prepareStatement("SELECT id, username FROM delivery_partners");
                                ResultSet resultsChat = psChat.executeQuery();

                                // NGO's chatId from session (for unread count check)
                                String chatId = (String) session.getAttribute("chatId");  
                            %>

                            <table class="chat-table">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Username</th>
                                        <th>Status</th>
                                        <th>Chat</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% while (resultsChat.next()) { 
                                        int dpId = resultsChat.getInt("id");
                                        String dpUsername = resultsChat.getString("username");
                                        String dpChatId = "DP_" + dpId;

                                        // Online status
                                        boolean isOnline = com.leftovershare.websocket.ChatServer.isOnline(dpChatId);

                                        // Unread message count
                                        int unreadCount = 0;
                                        try {
                                            PreparedStatement badgeQuery = conChat.prepareStatement(
                                                "SELECT COUNT(*) FROM chat_messages WHERE sender=? AND receiver=? AND is_read=FALSE"
                                            );
                                            badgeQuery.setString(1, dpChatId);
                                            badgeQuery.setString(2, chatId);
                                            ResultSet badgeRs = badgeQuery.executeQuery();
                                            if (badgeRs.next()) {
                                                unreadCount = badgeRs.getInt(1);
                                            }
                                            badgeRs.close();
                                            badgeQuery.close();
                                        } catch (Exception e) {
                                            e.printStackTrace();
                                        }
                                    %>
                                    <tr>
                                        <td><%= dpId %></td>
                                        <td><%= dpUsername %></td>
                                        <td>
                                            <span class="online-indicator <%= isOnline ? "online" : "offline" %>"></span>
                                            <%= isOnline ? "Online" : "Offline" %>
                                        </td>
                                        <td>
                                            <div style="position: relative; display: inline-block;">
                                                <% if (unreadCount > 0) { %>
                                                    <span class="notification-badge">
                                                        <%= unreadCount %>
                                                    </span>
                                                <% } %>
                                                <a href="chat.jsp?deliveryId=<%= dpId %>" class="btn btn-secondary btn-sm">
                                                    <i class="fas fa-comments"></i> Chat
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                    <% } 
                                        resultsChat.close();
                                        psChat.close();
                                        conChat.close();
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </section>

            <!-- DreamDrop Section -->
            <section class="dreamdrop-section">
                <h2 class="section-title">
                    <i class="fas fa-gift"></i> DreamDrops Available to Claim
                </h2>
                
                <%
                    List<DreamDrop> dreamDrops = (List<DreamDrop>) request.getAttribute("dreamDrops");
                    if (dreamDrops == null || dreamDrops.isEmpty()) {
                %>
                    <div class="card">
                        <div class="empty-state">
                            <i class="fas fa-box-open"></i>
                            <h3>No DreamDrops available</h3>
                            <p>There are currently no scheduled DreamDrops to claim.</p>
                        </div>
                    </div>
                <%
                    } else {
                %>
                    <div class="dreamdrops-grid">
                    <%
                        for (DreamDrop drop : dreamDrops) {
                            LocalDate today = LocalDate.now();
                            LocalDate scheduledDate = drop.getScheduledDate().toLocalDate();
                            long daysLeft = ChronoUnit.DAYS.between(today, scheduledDate);

                            String alertClass = "";
                            String alertMessage = "";
                            if (daysLeft == 0) {
                                alertClass = "alert-today";
                                alertMessage = "Pickup Today!";
                            } else if (daysLeft == 1) {
                                alertClass = "alert-tomorrow";
                                alertMessage = "Expiring Tomorrow!";
                            }
                    %>
                        <div class="dreamdrop-card">
                            <div class="dreamdrop-header">
                                <h3><i class="fas fa-utensils"></i> <%= drop.getFoodItem() %></h3>
                            </div>
                            <div class="dreamdrop-body">
                                <p><strong>Quantity:</strong> <span class="status-badge status-available"><%= drop.getQuantity() %></span></p>
                                <p><strong>Scheduled Date:</strong> <%= scheduledDate %></p>
                                <p><strong>Location:</strong> <i class="fas fa-map-marker-alt"></i> <%= drop.getLocation() %></p>
                                <% if (!alertMessage.isEmpty()) { %>
                                    <div class="alert-tag <%= alertClass %>">
                                        <i class="fas fa-exclamation-circle"></i> <%= alertMessage %>
                                    </div>
                                <% } %>
                            </div>
                            <div class="dreamdrop-footer">
                                <form action="ClaimDreamDropServlet" method="post">
                                    <input type="hidden" name="dropId" value="<%= drop.getId() %>">
                                    <button type="submit" class="btn btn-secondary">
                                        <i class="fas fa-hand-holding-heart"></i> Claim This DreamDrop
                                    </button>
                                </form>
                            </div>
                        </div>
                    <%
                        }
                    %>
                    </div>
                <%
                    }
                %>
            </section>
        </div>
    </main>

    <footer>
        <div class="container">
            <p>&copy; 2023 CareBites - Fighting Food Waste, Feeding Communities</p>
        </div>
    </footer>
<%
        String msg = (String) session.getAttribute("msg");
        if (msg != null) {
            session.removeAttribute("msg");

            if ("accepted".equals(msg)) {
                String donorName = (String) session.getAttribute("donorName");
                String donorEmail = (String) session.getAttribute("donorEmail");
                String donorPhone = (String) session.getAttribute("donorPhone");
                String donorAddress = (String) session.getAttribute("donorAddress");

                session.removeAttribute("donorName");
                session.removeAttribute("donorEmail");
                session.removeAttribute("donorPhone");
                session.removeAttribute("donorAddress");
    %>
            <script>
                setTimeout(function() {
                    alert(
                        "✅ Donation accepted successfully!\n\nDonor Contact Information:\n" +
                        "Name: <%= donorName != null ? donorName : "N/A" %>\n" +
                        "Email: <%= donorEmail != null ? donorEmail : "N/A" %>\n" +
                        "Phone: <%= donorPhone != null ? donorPhone : "N/A" %>\n" +
                        "Address: <%= donorAddress != null ? donorAddress : "N/A" %>\n\n" +
                        "Please contact the donor to arrange pickup."
                    );
                }, 500);
            </script>
    <%
            } else if ("declined".equals(msg)) {
    %>
            <script>
                setTimeout(function() {
                    alert("❌ Donation has been declined.");
                }, 500);
            </script>
    <%
            } else if ("error".equals(msg)) {
    %>
            <script>
                setTimeout(function() {
                    alert("⚠️ Something went wrong. Please try again.");
                }, 500);
            </script>
    <%
            }
        }
    %>   
</body>
</html>