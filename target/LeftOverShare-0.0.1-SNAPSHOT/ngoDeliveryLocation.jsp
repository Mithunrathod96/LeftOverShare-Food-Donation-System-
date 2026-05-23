<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
  String coords = (String) request.getAttribute("deliveryCoords");
  String coins = request.getAttribute("coinsEarned").toString();
  
  // Parse coordinates for better display
  String[] coordParts = coords != null ? coords.split(",") : new String[]{"0", "0"};
  String latitude = coordParts.length > 0 ? coordParts[0].trim() : "0";
  String longitude = coordParts.length > 1 ? coordParts[1].trim() : "0";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delivery Confirmation | LeftoverShare</title>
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
            display: flex;
            flex-direction: column;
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

        .nav-menu {
            display: flex;
            gap: 2rem;
        }

        .nav-link {
            font-weight: 500;
            color: var(--text-dark);
            text-decoration: none;
            transition: var(--transition);
            position: relative;
        }

        .nav-link:hover {
            color: var(--primary);
        }

        .nav-link::after {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--primary);
            transition: var(--transition);
        }

        .nav-link:hover::after {
            width: 100%;
        }

        /* Main Content */
        .main-container {
            flex: 1;
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 2rem 20px;
        }

        /* Success Confirmation */
        .confirmation-section {
            background: var(--white);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 3rem;
            margin-bottom: 2rem;
            text-align: center;
            position: relative;
            overflow: hidden;
        }

        .confirmation-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 5px;
            background: var(--gradient-success);
        }

        .confirmation-icon {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: var(--gradient-success);
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1.5rem;
            font-size: 3rem;
            color: var(--white);
            animation: bounce 1s ease infinite alternate;
        }

        @keyframes bounce {
            from { transform: translateY(0); }
            to { transform: translateY(-10px); }
        }

        .confirmation-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2.5rem;
            color: var(--primary-dark);
            margin-bottom: 1rem;
        }

        .confirmation-subtitle {
            font-size: 1.2rem;
            color: var(--text-light);
            margin-bottom: 2rem;
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

        /* Stats Cards */
        .stats-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--white);
            border-radius: 15px;
            box-shadow: var(--shadow);
            padding: 2rem;
            display: flex;
            align-items: center;
            gap: 1.5rem;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }

        .stat-icon {
            width: 70px;
            height: 70px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.8rem;
            color: var(--white);
        }

        .stat-icon.coins {
            background: var(--gradient-secondary);
        }

        .stat-icon.location {
            background: var(--gradient-primary);
        }

        .stat-icon.impact {
            background: linear-gradient(135deg, #9C27B0, #E91E63);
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
            font-size: 1rem;
        }

        .stat-details {
            font-size: 0.9rem;
            color: var(--text-light);
            margin-top: 0.5rem;
        }

        /* Map Section */
        .map-section {
            background: var(--white);
            border-radius: 20px;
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

        .map-container {
            position: relative;
            height: 400px;
            overflow: hidden;
        }

        #deliveryMap {
            width: 100%;
            height: 100%;
            border: none;
        }

        .map-overlay {
            position: absolute;
            top: 20px;
            right: 20px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 10px;
            padding: 1rem;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            max-width: 250px;
        }

        .overlay-title {
            font-weight: 600;
            margin-bottom: 0.5rem;
            color: var(--primary-dark);
        }

        .coordinates {
            font-family: monospace;
            background: var(--gray-light);
            padding: 0.5rem;
            border-radius: 5px;
            margin-bottom: 1rem;
            font-size: 0.9rem;
        }

        /* Impact Section */
        .impact-section {
            background: var(--white);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2rem;
            margin-bottom: 2rem;
        }

        .impact-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
            margin-top: 1.5rem;
        }

        .impact-item {
            text-align: center;
            padding: 1.5rem;
            background: var(--primary-light);
            border-radius: 10px;
            color: var(--white);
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

        /* Next Steps */
        .next-steps {
            background: var(--white);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 2rem;
        }

        .steps-container {
            display: flex;
            gap: 1.5rem;
            margin-top: 1.5rem;
            flex-wrap: wrap;
        }

        .step-card {
            flex: 1;
            min-width: 200px;
            background: var(--gray-light);
            border-radius: 10px;
            padding: 1.5rem;
            text-align: center;
            transition: var(--transition);
        }

        .step-card:hover {
            background: var(--primary-light);
            color: var(--white);
            transform: translateY(-5px);
        }

        .step-icon {
            font-size: 2rem;
            margin-bottom: 1rem;
        }

        .step-title {
            font-weight: 600;
            margin-bottom: 0.5rem;
        }

        .step-description {
            font-size: 0.9rem;
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 1rem;
            justify-content: center;
            margin-top: 2rem;
            flex-wrap: wrap;
        }

        .btn {
            padding: 0.9rem 2rem;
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

        .btn-accent {
            background: var(--gradient-secondary);
            color: var(--white);
            box-shadow: 0 4px 15px rgba(255, 152, 0, 0.3);
        }

        .btn-accent:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(255, 152, 0, 0.4);
        }

        /* Footer */
        .footer {
            background: var(--primary-dark);
            color: var(--white);
            padding: 2rem 0;
            margin-top: auto;
        }

        .footer-container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
            text-align: center;
        }

        .footer-text {
            opacity: 0.8;
            font-size: 0.9rem;
        }

        /* Celebration Animation */
        .confetti {
            position: fixed;
            width: 10px;
            height: 10px;
            background: var(--secondary);
            opacity: 0;
            z-index: 1000;
            animation: confetti-fall 5s ease-in-out forwards;
        }

        @keyframes confetti-fall {
            0% {
                transform: translateY(-100px) rotate(0deg);
                opacity: 1;
            }
            100% {
                transform: translateY(100vh) rotate(360deg);
                opacity: 0;
            }
        }

        /* Responsive Styles */
        @media (max-width: 768px) {
            .main-container {
                padding: 1rem 15px;
            }
            
            .confirmation-section {
                padding: 2rem;
            }
            
            .confirmation-title {
                font-size: 2rem;
            }
            
            .stats-container {
                grid-template-columns: 1fr;
            }
            
            .stat-card {
                flex-direction: column;
                text-align: center;
            }
            
            .action-buttons {
                flex-direction: column;
                align-items: center;
            }
            
            .btn {
                width: 100%;
                justify-content: center;
            }
            
            .map-overlay {
                position: relative;
                top: 0;
                right: 0;
                max-width: 100%;
                border-radius: 0;
            }
        }

        @media (max-width: 480px) {
            .confirmation-section {
                padding: 1.5rem;
            }
            
            .confirmation-title {
                font-size: 1.8rem;
            }
            
            .section-header {
                padding: 1rem;
            }
            
            .impact-grid {
                grid-template-columns: 1fr;
            }
            
            .steps-container {
                flex-direction: column;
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
            
            <nav>
                <div class="nav-menu">
                    <a href="index.jsp" class="nav-link">Home</a>
                    <a href="deliveryDashboard.jsp" class="nav-link">Dashboard</a>
                    <a href="deliveryHistory.jsp" class="nav-link">History</a>
                    <a href="Logout.jsp" class="nav-link">Logout</a>
                </div>
            </nav>
        </div>
    </header>

    <!-- Main Content -->
    <div class="main-container">
        <!-- Success Confirmation -->
        <section class="confirmation-section animated">
            <div class="confirmation-icon">
                <i class="fas fa-check"></i>
            </div>
            <h1 class="confirmation-title">Delivery Completed Successfully!</h1>
            <p class="confirmation-subtitle">Thank you for your contribution to reducing food waste and helping those in need. Your delivery has been recorded and coins have been added to your account.</p>
            
            <div class="action-buttons">
                <a href="deliveryDashboard.jsp" class="btn btn-primary">
                    <i class="fas fa-tachometer-alt"></i> Back to Dashboard
                </a>
                <a href="deliveryHistory.jsp" class="btn btn-secondary">
                    <i class="fas fa-history"></i> View Delivery History
                </a>
                <a href="redeemCoins.jsp" class="btn btn-accent">
                    <i class="fas fa-gift"></i> Redeem Coins
                </a>
            </div>
        </section>

        <!-- Stats Cards -->
        <div class="stats-container">
            <div class="stat-card animated delay-1">
                <div class="stat-icon coins">
                    <i class="fas fa-coins"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value">+<%= coins %></div>
                    <div class="stat-label">Coins Earned</div>
                    <div class="stat-details">Added to your account balance</div>
                </div>
            </div>
            
            <div class="stat-card animated delay-2">
                <div class="stat-icon location">
                    <i class="fas fa-map-marker-alt"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value">Delivery #<%= (int)(Math.random() * 1000) %></div>
                    <div class="stat-label">Completed</div>
                    <div class="stat-details">Food delivered to recipient</div>
                </div>
            </div>
            
            <div class="stat-card animated delay-3">
                <div class="stat-icon impact">
                    <i class="fas fa-leaf"></i>
                </div>
                <div class="stat-info">
                    <div class="stat-value">5kg</div>
                    <div class="stat-label">CO₂ Saved</div>
                    <div class="stat-details">Environmental impact</div>
                </div>
            </div>
        </div>

        <!-- Map Section -->
        <section class="map-section animated delay-1">
            <div class="section-header">
                <i class="fas fa-map-marked-alt"></i>
                <h2>Delivery Location</h2>
            </div>
            <div class="map-container">
                <iframe
                    id="deliveryMap"
                    src="https://maps.google.com/maps?q=<%= coords %>&z=15&output=embed"
                    allowfullscreen>
                </iframe>
                <div class="map-overlay">
                    <div class="overlay-title">Delivery Coordinates</div>
                    <div class="coordinates"><%= coords %></div>
                    <div class="overlay-title">Location Details</div>
                    <p>Latitude: <%= latitude %></p>
                    <p>Longitude: <%= longitude %></p>
                </div>
            </div>
        </section>

        <!-- Impact Section -->
        <section class="impact-section animated delay-2">
            <div class="section-header" style="border-radius: 10px 10px 0 0;">
                <i class="fas fa-chart-line"></i>
                <h2>Your Impact</h2>
            </div>
            <p style="padding: 1.5rem 0 0 0;">This delivery contributes to our collective mission to reduce food waste and help those in need.</p>
            
            <div class="impact-grid">
                <div class="impact-item">
                    <div class="impact-value">10</div>
                    <div class="impact-label">Meals Provided</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value">5kg</div>
                    <div class="impact-label">Food Waste Prevented</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value">2</div>
                    <div class="impact-label">Families Helped</div>
                </div>
                <div class="impact-item">
                    <div class="impact-value">15km</div>
                    <div class="impact-label">Distance Traveled</div>
                </div>
            </div>
        </section>

        <!-- Next Steps -->
        <section class="next-steps animated delay-3">
            <h2 style="margin-bottom: 1rem;">What's Next?</h2>
            <p>Continue making a difference with these next steps:</p>
            
            <div class="steps-container">
                <div class="step-card">
                    <div class="step-icon">
                        <i class="fas fa-tasks"></i>
                    </div>
                    <div class="step-title">Check for New Deliveries</div>
                    <div class="step-description">See if there are more deliveries available in your area</div>
                </div>
                
                <div class="step-card">
                    <div class="step-icon">
                        <i class="fas fa-star"></i>
                    </div>
                    <div class="step-title">Earn Ratings</div>
                    <div class="step-description">Receive feedback from NGOs you deliver to</div>
                </div>
                
                <div class="step-card">
                    <div class="step-icon">
                        <i class="fas fa-gift"></i>
                    </div>
                    <div class="step-title">Redeem Coins</div>
                    <div class="step-description">Use your earned coins for rewards</div>
                </div>
            </div>
        </section>
    </div>

    <!-- Footer -->
    <footer class="footer">
        <div class="footer-container">
            <p class="footer-text">LeftoverShare Delivery Portal © 2023 | Making a difference one delivery at a time</p>
        </div>
    </footer>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Create celebration confetti
            function createConfetti() {
                const colors = ['#4CAF50', '#FF9800', '#2196F3', '#9C27B0'];
                for (let i = 0; i < 50; i++) {
                    const confetti = document.createElement('div');
                    confetti.className = 'confetti';
                    confetti.style.left = Math.random() * 100 + 'vw';
                    confetti.style.background = colors[Math.floor(Math.random() * colors.length)];
                    confetti.style.width = Math.random() * 10 + 5 + 'px';
                    confetti.style.height = Math.random() * 10 + 5 + 'px';
                    confetti.style.animationDelay = Math.random() * 5 + 's';
                    document.body.appendChild(confetti);
                    
                    // Remove confetti after animation
                    setTimeout(() => {
                        confetti.remove();
                    }, 6000);
                }
            }
            
            // Trigger confetti on page load
            createConfetti();
            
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
            
            // Simulate coin counter animation
            const coinValue = document.querySelector('.stat-value');
            if (coinValue && coinValue.textContent.startsWith('+')) {
                const targetCoins = parseInt(<%= coins %>);
                let currentCoins = 0;
                const increment = Math.ceil(targetCoins / 30);
                
                const coinCounter = setInterval(() => {
                    currentCoins += increment;
                    if (currentCoins >= targetCoins) {
                        currentCoins = targetCoins;
                        clearInterval(coinCounter);
                    }
                    coinValue.textContent = '+' + currentCoins;
                }, 50);
            }
        });
    </script>
</body>
</html>