<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verify Donation OTP | LeftoverShare</title>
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

        .otp-container {
            width: 100%;
            max-width: 450px;
            margin: 0 auto;
        }

        .otp-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            transition: var(--transition);
        }

        .otp-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 2rem;
            text-align: center;
        }

        .otp-icon {
            font-size: 3rem;
            margin-bottom: 1rem;
            animation: pulse 1.5s infinite;
        }

        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }

        .otp-header h1 {
            font-size: 1.8rem;
            margin-bottom: 0.5rem;
            font-weight: 600;
        }

        .otp-header p {
            opacity: 0.9;
            font-size: 1rem;
        }

        .otp-body {
            padding: 2rem;
        }

        .otp-form {
            display: flex;
            flex-direction: column;
            gap: 1.5rem;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        .otp-input-container {
            display: flex;
            justify-content: center;
            gap: 0.8rem;
            margin: 1rem 0;
        }

        .otp-input {
            width: 50px;
            height: 60px;
            border: 2px solid #ddd;
            border-radius: 8px;
            text-align: center;
            font-size: 1.5rem;
            font-weight: 600;
            transition: var(--transition);
        }

        .otp-input:focus {
            border-color: var(--primary);
            outline: none;
            box-shadow: 0 0 0 3px rgba(76, 175, 80, 0.2);
            transform: translateY(-2px);
        }

        .otp-input.filled {
            border-color: var(--primary);
            background-color: var(--primary-light);
        }

        .btn-verify {
            background: var(--primary);
            color: white;
            border: none;
            padding: 1rem;
            border-radius: 50px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 0.5rem;
            margin-top: 1rem;
        }

        .btn-verify:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.2);
        }

        .btn-verify:active {
            transform: translateY(0);
        }

        .resend-otp {
            text-align: center;
            margin-top: 1.5rem;
            color: var(--gray);
        }

        .resend-link {
            color: var(--secondary);
            text-decoration: none;
            font-weight: 500;
            transition: var(--transition);
        }

        .resend-link:hover {
            color: var(--primary-dark);
            text-decoration: underline;
        }

        .error-message {
            background-color: rgba(220, 53, 69, 0.1);
            color: var(--danger);
            padding: 0.8rem;
            border-radius: var(--border-radius);
            text-align: center;
            margin-top: 1rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
        }

        .success-message {
            background-color: rgba(40, 167, 69, 0.1);
            color: var(--success);
            padding: 0.8rem;
            border-radius: var(--border-radius);
            text-align: center;
            margin-top: 1rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
        }

        .otp-footer {
            text-align: center;
            padding: 1.5rem;
            background-color: var(--light);
            color: var(--gray);
            font-size: 0.9rem;
        }

        .otp-footer a {
            color: var(--primary);
            text-decoration: none;
        }

        .otp-footer a:hover {
            text-decoration: underline;
        }

        /* Responsive Design */
        @media (max-width: 576px) {
            .otp-container {
                max-width: 100%;
            }
            
            .otp-header {
                padding: 1.5rem;
            }
            
            .otp-body {
                padding: 1.5rem;
            }
            
            .otp-input {
                width: 45px;
                height: 55px;
                font-size: 1.3rem;
            }
            
            .otp-input-container {
                gap: 0.5rem;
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
    <div class="otp-container">
        <div class="otp-card">
            <div class="otp-header">
                <div class="otp-icon">
                    <i class="fas fa-shield-alt"></i>
                </div>
                <h1>Verify Your Donation</h1>
                <p>Enter the 6-digit OTP sent to your email</p>
            </div>
            
            <div class="otp-body">
                <form class="otp-form" action="VerifyOtpServlet" method="post" id="otpForm">
                    <input type="hidden" name="donationId" value="<%= request.getParameter("donationId") %>">
                    
                    <div class="form-group">
                        <label for="otp" style="font-weight: 500; margin-bottom: 1rem;">One-Time Password</label>
                        <div class="otp-input-container">
                            <input type="text" class="otp-input" maxlength="1" pattern="[0-9]" inputmode="numeric" autocomplete="one-time-code" required>
                            <input type="text" class="otp-input" maxlength="1" pattern="[0-9]" inputmode="numeric" required>
                            <input type="text" class="otp-input" maxlength="1" pattern="[0-9]" inputmode="numeric" required>
                            <input type="text" class="otp-input" maxlength="1" pattern="[0-9]" inputmode="numeric" required>
                            <input type="text" class="otp-input" maxlength="1" pattern="[0-9]" inputmode="numeric" required>
                            <input type="text" class="otp-input" maxlength="1" pattern="[0-9]" inputmode="numeric" required>
                        </div>
                        <input type="hidden" name="otp" id="fullOtp">
                    </div>
                    
                    <button type="submit" class="btn-verify" id="verifyBtn">
                        <i class="fas fa-check-circle"></i> Verify OTP
                    </button>
                </form>
                
                <div class="resend-otp">
                    <p>Didn't receive the code? <a href="#" class="resend-link" id="resendLink">Resend OTP</a></p>
                </div>
                
                <%
                    String msg = request.getParameter("msg");
                    if ("invalid".equals(msg)) {
                %>
                    <div class="error-message">
                        <i class="fas fa-exclamation-circle"></i> Invalid OTP. Please try again.
                    </div>
                <% } %>
                
                <%
                    if ("sent".equals(msg)) {
                %>
                    <div class="success-message">
                        <i class="fas fa-check-circle"></i> OTP has been sent to your email.
                    </div>
                <% } %>
            </div>
            
            <div class="otp-footer">
                <p>Need help? <a href="#">Contact Support</a></p>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const otpInputs = document.querySelectorAll('.otp-input');
            const fullOtpInput = document.getElementById('fullOtp');
            const form = document.getElementById('otpForm');
            const verifyBtn = document.getElementById('verifyBtn');
            const resendLink = document.getElementById('resendLink');
            
            // Focus on first input on load
            otpInputs[0].focus();
            
            // Handle OTP input
            otpInputs.forEach((input, index) => {
                input.addEventListener('input', function() {
                    // If input has value, move to next
                    if (this.value.length === 1) {
                        if (index < otpInputs.length - 1) {
                            otpInputs[index + 1].focus();
                        }
                        this.classList.add('filled');
                    } else {
                        this.classList.remove('filled');
                    }
                    
                    updateFullOtp();
                });
                
                input.addEventListener('keydown', function(e) {
                    // Handle backspace
                    if (e.key === 'Backspace' && this.value === '' && index > 0) {
                        otpInputs[index - 1].focus();
                    }
                });
            });
            
            // Update the hidden input with full OTP
            function updateFullOtp() {
                let fullOtp = '';
                otpInputs.forEach(input => {
                    fullOtp += input.value;
                });
                fullOtpInput.value = fullOtp;
            }
            
            // Form submission
            form.addEventListener('submit', function(e) {
                const fullOtp = fullOtpInput.value;
                
                if (fullOtp.length !== 6) {
                    e.preventDefault();
                    // Shake animation for error
                    form.classList.add('error');
                    setTimeout(() => {
                        form.classList.remove('error');
                    }, 500);
                    
                    // Highlight empty inputs
                    otpInputs.forEach(input => {
                        if (input.value === '') {
                            input.style.borderColor = 'var(--danger)';
                        }
                    });
                    
                    return false;
                }
                
                // Show loading state
                verifyBtn.innerHTML = '<span class="loading"></span> Verifying...';
                verifyBtn.disabled = true;
            });
            
            // Resend OTP functionality
            resendLink.addEventListener('click', function(e) {
                e.preventDefault();
                
                // Show loading state
                const originalText = this.innerHTML;
                this.innerHTML = '<span class="loading"></span> Sending...';
                
                // Simulate API call
                setTimeout(() => {
                    this.innerHTML = originalText;
                    
                    // Show success message
                    const successMsg = document.createElement('div');
                    successMsg.className = 'success-message';
                    successMsg.innerHTML = '<i class="fas fa-check-circle"></i> OTP has been resent to your email.';
                    
                    const errorMsg = document.querySelector('.error-message');
                    if (errorMsg) {
                        errorMsg.remove();
                    }
                    
                    const existingSuccess = document.querySelector('.success-message');
                    if (existingSuccess) {
                        existingSuccess.remove();
                    }
                    
                    document.querySelector('.otp-body').appendChild(successMsg);
                    
                    // Remove after 5 seconds
                    setTimeout(() => {
                        successMsg.remove();
                    }, 5000);
                    
                }, 1500);
            });
            
            // Paste OTP from clipboard
            document.addEventListener('paste', function(e) {
                const pasteData = e.clipboardData.getData('text');
                if (pasteData.length === 6 && /^\d+$/.test(pasteData)) {
                    e.preventDefault();
                    
                    const digits = pasteData.split('');
                    otpInputs.forEach((input, index) => {
                        if (index < digits.length) {
                            input.value = digits[index];
                            input.classList.add('filled');
                        }
                    });
                    
                    updateFullOtp();
                    
                    // Focus on last input
                    if (otpInputs.length > 0) {
                        otpInputs[Math.min(5, digits.length - 1)].focus();
                    }
                }
            });
        });
    </script>
</body>
</html>