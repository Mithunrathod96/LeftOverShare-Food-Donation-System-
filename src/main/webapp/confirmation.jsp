<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pickup Verified | LeftoverShare</title>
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
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #e8f5e9 0%, #f1f8e9 100%);
            color: #333;
            line-height: 1.6;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .confirmation-container {
            width: 100%;
            max-width: 600px;
        }

        .confirmation-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            transition: var(--transition);
            text-align: center;
        }

        .confirmation-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 3rem 2rem;
            position: relative;
        }

        .confetti {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            overflow: hidden;
        }

        .confetti-piece {
            position: absolute;
            width: 10px;
            height: 10px;
            background: #fff;
            opacity: 0.7;
            border-radius: 50%;
        }

        .confetti-piece:nth-child(1) {
            top: 10%;
            left: 20%;
            background: #FFD700;
            animation: fall 10s linear infinite;
            animation-delay: 0s;
        }

        .confetti-piece:nth-child(2) {
            top: 5%;
            left: 40%;
            background: #FF4136;
            animation: fall 8s linear infinite;
            animation-delay: 1s;
        }

        .confetti-piece:nth-child(3) {
            top: 15%;
            left: 60%;
            background: #0074D9;
            animation: fall 12s linear infinite;
            animation-delay: 2s;
        }

        .confetti-piece:nth-child(4) {
            top: 20%;
            left: 80%;
            background: #2ECC40;
            animation: fall 9s linear infinite;
            animation-delay: 0.5s;
        }

        .confetti-piece:nth-child(5) {
            top: 25%;
            left: 30%;
            background: #B10DC9;
            animation: fall 11s linear infinite;
            animation-delay: 1.5s;
        }

        @keyframes fall {
            0% {
                transform: translateY(-100px) rotate(0deg);
                opacity: 1;
            }
            100% {
                transform: translateY(500px) rotate(360deg);
                opacity: 0;
            }
        }

        .confirmation-icon {
            font-size: 4rem;
            margin-bottom: 1rem;
            display: inline-block;
            animation: celebrate 1s ease infinite;
        }

        @keyframes celebrate {
            0%, 100% {
                transform: scale(1) rotate(0deg);
            }
            25% {
                transform: scale(1.2) rotate(5deg);
            }
            50% {
                transform: scale(1.1) rotate(-5deg);
            }
            75% {
                transform: scale(1.2) rotate(5deg);
            }
        }

        .confirmation-header h1 {
            font-size: 2.2rem;
            margin-bottom: 0.5rem;
            font-weight: 700;
        }

        .confirmation-header p {
            opacity: 0.9;
            font-size: 1.1rem;
        }

        .confirmation-body {
            padding: 2.5rem 2rem;
        }

        .confirmation-message {
            margin-bottom: 2rem;
            font-size: 1.1rem;
            line-height: 1.8;
        }

        .impact-stats {
            display: flex;
            justify-content: center;
            gap: 1.5rem;
            margin: 2rem 0;
            flex-wrap: wrap;
        }

        .stat-item {
            background: var(--primary-light);
            padding: 1.2rem;
            border-radius: var(--border-radius);
            min-width: 120px;
            transition: var(--transition);
        }

        .stat-item:hover {
            transform: translateY(-5px);
            box-shadow: var(--box-shadow);
        }

        .stat-icon {
            font-size: 1.8rem;
            margin-bottom: 0.5rem;
            color: var(--primary-dark);
        }

        .stat-value {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.3rem;
        }

        .stat-label {
            color: var(--dark);
            font-size: 0.9rem;
        }

        .confirmation-form {
            margin-top: 2rem;
        }

        .btn-confirm {
            background: var(--primary);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 50px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            box-shadow: 0 4px 15px rgba(76, 175, 80, 0.3);
        }

        .btn-confirm:hover {
            background: var(--primary-dark);
            transform: translateY(-3px);
            box-shadow: 0 6px 20px rgba(76, 175, 80, 0.4);
        }

        .btn-confirm:active {
            transform: translateY(0);
        }

        .confirmation-footer {
            padding: 1.5rem;
            background-color: var(--light);
            color: var(--gray);
            font-size: 0.9rem;
        }

        .confirmation-footer a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
        }

        .confirmation-footer a:hover {
            text-decoration: underline;
        }

        /* Celebration animation */
        @keyframes float {
            0%, 100% {
                transform: translateY(0);
            }
            50% {
                transform: translateY(-10px);
            }
        }

        .celebrate {
            animation: float 3s ease infinite;
        }

        /* Responsive Design */
        @media (max-width: 576px) {
            .confirmation-container {
                max-width: 100%;
            }
            
            .confirmation-header {
                padding: 2rem 1.5rem;
            }
            
            .confirmation-body {
                padding: 2rem 1.5rem;
            }
            
            .impact-stats {
                gap: 1rem;
            }
            
            .stat-item {
                min-width: 100px;
                padding: 1rem;
            }
            
            .confirmation-icon {
                font-size: 3rem;
            }
            
            .confirmation-header h1 {
                font-size: 1.8rem;
            }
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
    </style>
</head>
<body>
    <div class="confirmation-container">
        <div class="confirmation-card">
            <div class="confirmation-header">
                <div class="confetti">
                    <div class="confetti-piece"></div>
                    <div class="confetti-piece"></div>
                    <div class="confetti-piece"></div>
                    <div class="confetti-piece"></div>
                    <div class="confetti-piece"></div>
                </div>
                <div class="confirmation-icon celebrate">
                    <i class="fas fa-check-circle"></i>
                </div>
                <h1>Donation Pickup Verified 🎉</h1>
                <p>Thank you for your contribution to our mission</p>
            </div>
            
            <div class="confirmation-body">
                <div class="confirmation-message">
                    <p>Thank you for completing this task. Your effort helps reduce food waste and feed those in need.</p>
                    <p>Together, we're making a difference in our community and helping the environment.</p>
                </div>

                <div class="impact-stats">
                    <div class="stat-item">
                        <div class="stat-icon">
                            <i class="fas fa-utensils"></i>
                        </div>
                        <div class="stat-value">12</div>
                        <div class="stat-label">Meals Provided</div>
                    </div>
                    
                    <div class="stat-item">
                        <div class="stat-icon">
                            <i class="fas fa-weight"></i>
                        </div>
                        <div class="stat-value">5.2kg</div>
                        <div class="stat-label">Food Saved</div>
                    </div>
                    
                    <div class="stat-item">
                        <div class="stat-icon">
                            <i class="fas fa-cloud"></i>
                        </div>
                        <div class="stat-value">13kg</div>
                        <div class="stat-label">CO₂ Prevented</div>
                    </div>
                </div>

                <form class="confirmation-form" action="ConfirmPickupServlet" method="post">
                    <input type="hidden" name="donationId" value="<%= request.getParameter("donationId") %>">
                    <button type="submit" class="btn-confirm" id="confirmBtn">
                        <i class="fas fa-check-circle"></i> Confirm Pickup Completion
                    </button>
                </form>
            </div>
            
            <div class="confirmation-footer">
                <p>Return to <a href="dashboard.jsp">Dashboard</a> or <a href="availableDonations.jsp">View More Donations</a></p>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const confirmBtn = document.getElementById('confirmBtn');
            const confirmationForm = document.querySelector('.confirmation-form');
            
            // Form submission
            confirmationForm.addEventListener('submit', function(e) {
                // Show loading state
                confirmBtn.innerHTML = '<span class="loading"></span> Processing...';
                confirmBtn.disabled = true;
                
                // You could add additional validation here if needed
            });
            
            // Create additional confetti pieces dynamically
            function createConfetti() {
                const confettiContainer = document.querySelector('.confetti');
                const colors = ['#FF4136', '#0074D9', '#2ECC40', '#FFDC00', '#B10DC9', '#FF851B', '#39CCCC'];
                
                for (let i = 0; i < 15; i++) {
                    const piece = document.createElement('div');
                    piece.className = 'confetti-piece';
                    piece.style.left = Math.random() * 100 + '%';
                    piece.style.top = Math.random() * 20 + '%';
                    piece.style.backgroundColor = colors[Math.floor(Math.random() * colors.length)];
                    piece.style.width = (5 + Math.random() * 8) + 'px';
                    piece.style.height = piece.style.width;
                    piece.style.animation = `fall ${8 + Math.random() * 7}s linear infinite`;
                    piece.style.animationDelay = Math.random() * 5 + 's';
                    confettiContainer.appendChild(piece);
                }
            }
            
            createConfetti();
            
            // Add celebration effect to stats
            const statItems = document.querySelectorAll('.stat-item');
            statItems.forEach((item, index) => {
                item.style.animationDelay = (index * 0.2) + 's';
                item.classList.add('celebrate');
            });
        });
    </script>
</body>
</html>