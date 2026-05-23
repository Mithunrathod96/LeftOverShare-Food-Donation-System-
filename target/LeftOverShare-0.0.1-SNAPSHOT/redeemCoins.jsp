<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Redeem Coins | LeftoverShare</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style> 
        :root {
            --primary: #4CAF50;
            --primary-dark: #388E3C;
            --primary-light: #E8F5E9;
            --secondary: #FF9800;
            --accent: #2196F3;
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
            background: linear-gradient(135deg, #f5f7fa 0%, #e8f5e9 100%);
            color: #333;
            line-height: 1.6;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .redeem-container {
            width: 100%;
            max-width: 600px;
        }

        .redeem-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            transition: var(--transition);
        }

        .redeem-header {
            background: linear-gradient(135deg, var(--secondary) 0%, #F57C00 100%);
            color: white;
            padding: 2.5rem 2rem;
            text-align: center;
            position: relative;
        }

        .redeem-header::before {
            content: "";
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
            transform: rotate(30deg);
        }

        .redeem-icon {
            font-size: 3.5rem;
            margin-bottom: 1rem;
            position: relative;
            z-index: 1;
        }

        .redeem-header h1 {
            font-size: 1.8rem;
            margin-bottom: 0.5rem;
            font-weight: 700;
            position: relative;
            z-index: 1;
        }

        .redeem-header p {
            opacity: 0.9;
            font-size: 1.1rem;
            position: relative;
            z-index: 1;
        }

        .redeem-body {
            padding: 2.5rem 2rem;
        }

        .balance-container {
            background: var(--primary-light);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            text-align: center;
            margin-bottom: 2rem;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
        }

        .balance-label {
            font-size: 1rem;
            color: var(--gray);
            margin-bottom: 0.5rem;
        }

        .balance-amount {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--primary-dark);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
        }

        .coin-icon {
            font-size: 2rem;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }

        .redeem-form {
            display: flex;
            flex-direction: column;
            gap: 1.5rem;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        label {
            font-weight: 600;
            color: var(--dark);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .required::after {
            content: " *";
            color: var(--danger);
        }

        .form-control {
            width: 100%;
            padding: 1rem;
            border: 2px solid #e9ecef;
            border-radius: var(--border-radius);
            font-size: 1rem;
            transition: var(--transition);
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(76, 175, 80, 0.2);
        }

        .input-with-icon {
            position: relative;
        }

        .input-icon {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--gray);
        }

        .input-with-icon .form-control {
            padding-left: 3rem;
        }

        .conversion-rate {
            background: #f8f9fa;
            padding: 1rem;
            border-radius: var(--border-radius);
            text-align: center;
            margin: 1rem 0;
            border-left: 4px solid var(--secondary);
        }

        .conversion-rate p {
            margin: 0;
            color: var(--gray);
        }

        .conversion-rate strong {
            color: var(--secondary);
        }

        .btn-redeem {
            background: var(--secondary);
            color: white;
            border: none;
            padding: 1.2rem;
            border-radius: 50px;
            font-size: 1.2rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 0.8rem;
            margin-top: 1.5rem;
            box-shadow: 0 4px 15px rgba(255, 152, 0, 0.3);
        }

        .btn-redeem:hover {
            background: #F57C00;
            transform: translateY(-3px);
            box-shadow: 0 6px 20px rgba(255, 152, 0, 0.4);
        }

        .btn-redeem:active {
            transform: translateY(0);
        }

        .terms {
            margin-top: 1.5rem;
            padding: 1rem;
            background: #f8f9fa;
            border-radius: var(--border-radius);
            color: var(--gray);
            font-size: 0.9rem;
            text-align: center;
        }

        .terms a {
            color: var(--secondary);
            text-decoration: none;
            font-weight: 500;
        }

        .terms a:hover {
            text-decoration: underline;
        }

        .redeem-footer {
            text-align: center;
            padding: 1.5rem;
            background-color: var(--light);
            color: var(--gray);
            font-size: 0.9rem;
            border-top: 1px solid rgba(0, 0, 0, 0.05);
        }

        .redeem-footer a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
        }

        .redeem-footer a:hover {
            text-decoration: underline;
        }

        /* Responsive Design */
        @media (max-width: 576px) {
            .redeem-container {
                max-width: 100%;
            }
            
            .redeem-header {
                padding: 2rem 1.5rem;
            }
            
            .redeem-body {
                padding: 2rem 1.5rem;
            }
            
            .balance-amount {
                font-size: 2rem;
            }
            
            .btn-redeem {
                padding: 1rem;
                font-size: 1.1rem;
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

        /* Animation */
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .form-group {
            animation: fadeIn 0.5s ease forwards;
        }

        .form-group:nth-child(1) { animation-delay: 0.1s; }
        .form-group:nth-child(2) { animation-delay: 0.2s; }
        .form-group:nth-child(3) { animation-delay: 0.3s; }
        .form-group:nth-child(4) { animation-delay: 0.4s; }
        .form-group:nth-child(5) { animation-delay: 0.5s; }
    </style>
</head>
<body>
    <div class="redeem-container">
        <div class="redeem-card">
            <div class="redeem-header">
                <div class="redeem-icon">
                    <i class="fas fa-coins"></i>
                </div>
                <h1>Redeem Your Coins</h1>
                <p>Convert your rewards into real value</p>
            </div>
            
            <div class="redeem-body">
                <!-- Show current balance if available in session -->
                <div class="balance-container">
                    <div class="balance-label">Your Current Balance</div>
                    <div class="balance-amount">
                        <i class="fas fa-coins coin-icon"></i>
                        <%
                            Object balanceObj = session.getAttribute("coinsBalance");
                            if (balanceObj != null) {
                        %>
                            <%= balanceObj %>
                        <%
                            } else {
                        %>
                            0
                        <%
                            }
                        %>
                    </div>
                </div>

                <div class="conversion-rate">
                    <p><strong>Conversion Rate:</strong> 100 coins = ₹100.00</p>
                </div>

                <form class="redeem-form" action="RedeemCoinsServlet" method="post" id="redeemForm">
                    <div class="form-group">
                        <label for="coinsToRedeem" class="required">
                            <i class="fas fa-exchange-alt"></i> Coins to Redeem
                        </label>
                        <div class="input-with-icon">
                            <i class="fas fa-coins input-icon"></i>
                            <input type="number" name="coinsToRedeem" id="coinsToRedeem" class="form-control" 
                                   min="100" step="100" placeholder="Enter coins to redeem" required>
                        </div>
                        <small style="color: var(--gray);">Minimum redemption: 100 coins</small>
                    </div>

                    <div class="form-group">
                        <label for="accountHolder" class="required">
                            <i class="fas fa-user"></i> Account Holder Name
                        </label>
                        <div class="input-with-icon">
                            <i class="fas fa-user input-icon"></i>
                            <input type="text" name="accountHolder" id="accountHolder" class="form-control" 
                                   placeholder="Enter account holder name" required>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="accountNumber" class="required">
                            <i class="fas fa-university"></i> Bank Account Number
                        </label>
                        <div class="input-with-icon">
                            <i class="fas fa-university input-icon"></i>
                            <input type="text" name="accountNumber" id="accountNumber" class="form-control" 
                                   placeholder="Enter bank account number" required>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="ifscCode" class="required">
                            <i class="fas fa-code"></i> IFSC Code
                        </label>
                        <div class="input-with-icon">
                            <i class="fas fa-code input-icon"></i>
                            <input type="text" name="ifscCode" id="ifscCode" class="form-control" 
                                   placeholder="Enter IFSC code" required>
                        </div>
                    </div>

                    <button type="submit" class="btn-redeem" id="redeemBtn">
                        <i class="fas fa-gift"></i> Redeem Coins
                    </button>
                </form>

                <div class="terms">
                    <p>By redeeming coins, you agree to our <a href="#">Terms of Service</a> and <a href="#">Privacy Policy</a>. Processing may take 3-5 business days.</p>
                </div>
            </div>
            
            <div class="redeem-footer">
                <p>Need help? <a href="mailto:support@leftovershare.com">Contact Support</a></p>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const redeemForm = document.getElementById('redeemForm');
            const redeemBtn = document.getElementById('redeemBtn');
            const coinsInput = document.getElementById('coinsToRedeem');
            const balanceAmount = document.querySelector('.balance-amount');
            
            // Get current balance from the page
            const currentBalance = parseInt(balanceAmount.textContent.trim()) || 0;
            
            // Form validation
            redeemForm.addEventListener('submit', function(e) {
                const coinsToRedeem = parseInt(coinsInput.value);
                
                if (coinsToRedeem < 100) {
                    e.preventDefault();
                    alert('Minimum redemption amount is 100 coins.');
                    coinsInput.focus();
                    return;
                }
                
                if (coinsToRedeem > currentBalance) {
                    e.preventDefault();
                    alert('You cannot redeem more coins than your current balance.');
                    coinsInput.focus();
                    return;
                }
                
                if (!/^[A-Za-z\s]+$/.test(document.getElementById('accountHolder').value)) {
                    e.preventDefault();
                    alert('Please enter a valid account holder name (letters and spaces only).');
                    document.getElementById('accountHolder').focus();
                    return;
                }
                
                if (!/^\d{9,18}$/.test(document.getElementById('accountNumber').value)) {
                    e.preventDefault();
                    alert('Please enter a valid bank account number (9-18 digits).');
                    document.getElementById('accountNumber').focus();
                    return;
                }
                
                if (!/^[A-Z]{4}0[A-Z0-9]{6}$/.test(document.getElementById('ifscCode').value)) {
                    e.preventDefault();
                    alert('Please enter a valid IFSC code (e.g., SBIN0123456).');
                    document.getElementById('ifscCode').focus();
                    return;
                }
                
                // Show loading state
                redeemBtn.innerHTML = '<span class="loading"></span> Processing...';
                redeemBtn.disabled = true;
            });
            
            // Calculate and show equivalent amount in real-time (1:1 conversion)
            coinsInput.addEventListener('input', function() {
                const coins = parseInt(this.value) || 0;
                const amount = coins; // 1 coin = ₹1
                
                // Update conversion rate display
                const conversionElement = document.querySelector('.conversion-rate');
                if (coins > 0) {
                    conversionElement.innerHTML = `<p><strong>Conversion:</strong> ${coins} coins = ₹${amount.toFixed(2)}</p>`;
                } else {
                    conversionElement.innerHTML = '<p><strong>Conversion Rate:</strong> 100 coins = ₹100.00</p>';
                }
            });
            
            // Format account number input
            document.getElementById('accountNumber').addEventListener('input', function(e) {
                this.value = this.value.replace(/\D/g, '');
            });
            
            // Format IFSC code input
            document.getElementById('ifscCode').addEventListener('input', function(e) {
                this.value = this.value.toUpperCase();
            });
        });
    </script>
</body>
</html>