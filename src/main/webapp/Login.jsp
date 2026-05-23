<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>

<%
    String role = request.getParameter("role");
    String displayRole = "User";

    if (role == null || (!role.equals("user") && !role.equals("ngo") && !role.equals("admin") && !role.equals("delivery"))) {
        role = null;
    } else if (role.equals("ngo")) {
        displayRole = "NGO";
    } else if (role.equals("admin")) {
        displayRole = "Admin";
    } else if (role.equals("delivery")) {
        displayRole = "Delivery Partner";
    }

    // ✅ If the user is already authenticated and we have their ID in session, set chatId
    // This does NOT perform login — it just ensures chatId is available if session has role/id
    if (session.getAttribute("chatId") == null && session.getAttribute("userId") != null) {
        String rolePrefix = "";
        if ("user".equals(role)) rolePrefix = "USER";
        else if ("ngo".equals(role)) rolePrefix = "NGO";
        else if ("delivery".equals(role)) rolePrefix = "DP";
        else if ("admin".equals(role)) rolePrefix = "ADMIN";

        Long id = (Long) session.getAttribute("userId"); // or ngoId/deliveryId depending on your login logic
        if (id != null && rolePrefix.length() > 0) {
            session.setAttribute("chatId", rolePrefix + "_" + id);
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= (role != null ? displayRole : "Invalid") %> Login | CareBites</title>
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
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 1rem;
            position: relative;
            overflow-x: hidden;
        }

        body::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 320"><path fill="%232E7D32" fill-opacity="0.03" d="M0,128L48,138.7C96,149,192,171,288,165.3C384,160,480,128,576,133.3C672,139,768,181,864,181.3C960,181,1056,139,1152,128C1248,117,1344,139,1392,149.3L1440,160L1440,320L1392,320C1344,320,1248,320,1152,320C1056,320,960,320,864,320C768,320,672,320,576,320C480,320,384,320,288,320C192,320,96,320,48,320L0,320Z"></path></svg>');
            background-size: cover;
            background-position: bottom;
            z-index: -1;
        }

        .login-container {
            display: flex;
            width: 100%;
            max-width: 1000px;
            min-height: 600px;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: var(--shadow);
            background: var(--white);
        }

        /* Left Panel - Branding */
        .login-branding {
            flex: 1;
            background: var(--gradient-primary);
            color: var(--white);
            padding: 3rem;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            text-align: center;
            position: relative;
            overflow: hidden;
        }

        .login-branding::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 320"><path fill="%23ffffff" fill-opacity="0.05" d="M0,96L48,112C96,128,192,160,288,160C384,160,480,128,576,112C672,96,768,96,864,112C960,128,1056,160,1152,160C1248,160,1344,128,1392,112L1440,96L1440,320L1392,320C1344,320,1248,320,1152,320C1056,320,960,320,864,320C768,320,672,320,576,320C480,320,384,320,288,320C192,320,96,320,48,320L0,320Z"></path></svg>');
            background-size: cover;
            background-position: bottom;
        }

        .brand-logo {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 2rem;
            position: relative;
            z-index: 1;
        }

        .logo-icon {
            font-size: 3rem;
        }

        .logo-text {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2rem;
        }

        .logo-text span {
            color: var(--secondary);
        }

        .brand-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2.2rem;
            margin-bottom: 1rem;
            position: relative;
            z-index: 1;
        }

        .brand-subtitle {
            font-size: 1.1rem;
            opacity: 0.9;
            max-width: 80%;
            margin-bottom: 2rem;
            position: relative;
            z-index: 1;
        }

        .brand-features {
            display: flex;
            flex-direction: column;
            gap: 1rem;
            margin-top: 2rem;
            position: relative;
            z-index: 1;
        }

        .feature-item {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 0.9rem;
        }

        .feature-icon {
            width: 24px;
            height: 24px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.8rem;
        }

        /* Right Panel - Login Form */
        .login-form-container {
            flex: 1;
            padding: 3rem;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .form-header {
            margin-bottom: 2rem;
            text-align: center;
        }

        .role-badge {
            display: inline-block;
            padding: 0.5rem 1rem;
            background: var(--primary-light);
            color: var(--white);
            border-radius: 50px;
            font-size: 0.9rem;
            font-weight: 500;
            margin-bottom: 1rem;
        }

        .form-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.8rem;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .form-subtitle {
            color: var(--text-light);
            font-size: 1rem;
        }

        .login-form {
            width: 100%;
        }

        .form-group {
            margin-bottom: 1.5rem;
            position: relative;
        }

        .form-label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 500;
            color: var(--text-dark);
        }

        .input-with-icon {
            position: relative;
        }

        .input-icon {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-light);
            z-index: 1;
        }

        .form-input {
            width: 100%;
            padding: 0.8rem 1rem 0.8rem 3rem;
            border: 1px solid #ddd;
            border-radius: 10px;
            font-size: 1rem;
            font-family: inherit;
            transition: var(--transition);
            background: var(--white);
        }

        .form-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.1);
        }

        .form-options {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            font-size: 0.9rem;
        }

        .remember-me {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .forgot-password {
            color: var(--primary);
            text-decoration: none;
            transition: var(--transition);
        }

        .forgot-password:hover {
            color: var(--primary-dark);
            text-decoration: underline;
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
            justify-content: center;
            gap: 8px;
            width: 100%;
            font-family: inherit;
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
            margin-top: 1rem;
        }

        .btn-secondary:hover {
            background: rgba(46, 125, 50, 0.1);
            transform: translateY(-2px);
        }

        .form-footer {
            text-align: center;
            margin-top: 2rem;
            color: var(--text-light);
            font-size: 0.9rem;
        }

        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            color: var(--primary);
            text-decoration: none;
            margin-top: 1rem;
            transition: var(--transition);
        }

        .back-link:hover {
            color: var(--primary-dark);
            gap: 8px;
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

        /* Invalid Role Message */
        .invalid-role-container {
            background: var(--white);
            border-radius: 20px;
            box-shadow: var(--shadow);
            padding: 3rem;
            text-align: center;
            max-width: 500px;
            width: 100%;
        }

        .invalid-icon {
            font-size: 4rem;
            color: var(--accent);
            margin-bottom: 1.5rem;
        }

        .invalid-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.8rem;
            color: var(--accent);
            margin-bottom: 1rem;
        }

        .invalid-message {
            color: var(--text-light);
            margin-bottom: 2rem;
            line-height: 1.6;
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
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        /* Responsive Styles */
        @media (max-width: 768px) {
            .login-container {
                flex-direction: column;
                min-height: auto;
            }
            
            .login-branding {
                padding: 2rem;
                order: 2;
            }
            
            .login-form-container {
                padding: 2rem;
                order: 1;
            }
            
            .brand-title {
                font-size: 1.8rem;
            }
            
            .form-title {
                font-size: 1.5rem;
            }
        }

        @media (max-width: 480px) {
            body {
                padding: 0.5rem;
            }
            
            .login-branding, .login-form-container {
                padding: 1.5rem;
            }
            
            .brand-logo {
                flex-direction: column;
                gap: 5px;
            }
            
            .form-options {
                flex-direction: column;
                gap: 1rem;
                align-items: flex-start;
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
    </style>
</head>
<body>

<% if (role == null) { %>
    <div class="invalid-role-container animated">
        <div class="invalid-icon">
            <i class="fas fa-exclamation-triangle"></i>
        </div>
        <h2 class="invalid-title">Invalid Role Selection</h2>
        <p class="invalid-message">The role you selected is not valid. Please return to the home page and select a valid role to continue.</p>
        <a href="index.jsp" class="btn btn-primary">
            <i class="fas fa-arrow-left"></i> Back to Home
        </a>
    </div>
<% } else { %>
    <div class="login-container animated">
        <!-- Left Panel - Branding -->
        <div class="login-branding">
            <div class="brand-logo animated">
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
            
            <h1 class="brand-title animated delay-1">Welcome Back!</h1>
            <p class="brand-subtitle animated delay-1">Sign in to continue making a difference in your community by reducing food waste.</p>
            
            <div class="brand-features animated delay-2">
                <div class="feature-item">
                    <div class="feature-icon"><i class="fas fa-check"></i></div>
                    <span>Reduce food waste in your community</span>
                </div>
                <div class="feature-item">
                    <div class="feature-icon"><i class="fas fa-check"></i></div>
                    <span>Connect with local organizations</span>
                </div>
                <div class="feature-item">
                    <div class="feature-icon"><i class="fas fa-check"></i></div>
                    <span>Track your impact in real-time</span>
                </div>
            </div>
        </div>

        <!-- Right Panel - Login Form -->
        <div class="login-form-container">
            <div class="form-header animated">
                <div class="role-badge">
                    <%= displayRole %> Portal
                </div>
                <h2 class="form-title">Sign In to Your Account</h2>
                <p class="form-subtitle">Enter your credentials to access your dashboard</p>
            </div>

            <form action="LoginServlet" method="post" class="login-form animated delay-1">
                <input type="hidden" name="role" value="<%= role %>">
                
                <div class="form-group">
                    <label for="username" class="form-label">Username</label>
                    <div class="input-with-icon">
                        <i class="fas fa-user input-icon"></i>
                        <input type="text" id="username" name="username" class="form-input" placeholder="Enter your username" required>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="password" class="form-label">Password</label>
                    <div class="input-with-icon">
                        <i class="fas fa-lock input-icon"></i>
                        <input type="password" id="password" name="password" class="form-input" placeholder="Enter your password" required>
                    </div>
                </div>
                
                <div class="form-options">
                    <label class="remember-me">
                        <input type="checkbox" name="remember">
                        <span>Remember me</span>
                    </label>
                    <a href="#" class="forgot-password">Forgot password?</a>
                </div>
                
                <button type="submit" class="btn btn-primary" id="loginBtn">
                    <i class="fas fa-sign-in-alt"></i> Sign In
                </button>
                
                <button type="button" class="btn btn-secondary" onclick="window.location.href='Register.jsp?role=<%= role %>'">
                    <i class="fas fa-user-plus"></i> Create New Account
                </button>
            </form>
            
            <div class="form-footer animated delay-2">
                <p>Return to the home page</p>
                <a href="index.jsp" class="back-link">
                    <i class="fas fa-arrow-left"></i> Back to Home
                </a>
            </div>
        </div>
    </div>
<% } %>

<script>
    document.addEventListener('DOMContentLoaded', function() {
        const loginForm = document.querySelector('.login-form');
        const loginBtn = document.getElementById('loginBtn');
        
        if (loginForm) {
            loginForm.addEventListener('submit', function(e) {
                // Basic client-side validation
                const username = document.getElementById('username').value;
                const password = document.getElementById('password').value;
                
                if (!username || !password) {
                    e.preventDefault();
                    alert('Please fill in all required fields.');
                    return;
                }
                
                // Show loading state
                loginBtn.innerHTML = '<span class="loading"></span> Signing In...';
                loginBtn.disabled = true;
            });
        }
        
        // Add animation to form elements on focus
        const formInputs = document.querySelectorAll('.form-input');
        formInputs.forEach(input => {
            input.addEventListener('focus', function() {
                this.parentElement.classList.add('focused');
            });
            
            input.addEventListener('blur', function() {
                if (!this.value) {
                    this.parentElement.classList.remove('focused');
                }
            });
        });
        
        // Add subtle animation to page load
        const animatedElements = document.querySelectorAll('.animated');
        animatedElements.forEach((element, index) => {
            element.style.opacity = 0;
            element.style.transform = 'translateY(20px)';
            
            setTimeout(() => {
                element.style.opacity = 1;
                element.style.transform = 'translateY(0)';
            }, index * 200);
        });
    });
</script>

</body>
</html>