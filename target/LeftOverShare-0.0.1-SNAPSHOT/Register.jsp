<%@page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register | LeftoverShare</title>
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

        .registration-container {
            width: 100%;
            max-width: 500px;
        }

        .registration-card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
            transition: var(--transition);
        }

        .registration-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            color: white;
            padding: 2rem;
            text-align: center;
        }

        .registration-icon {
            font-size: 2.5rem;
            margin-bottom: 1rem;
        }

        .registration-header h1 {
            font-size: 1.8rem;
            margin-bottom: 0.5rem;
            font-weight: 600;
        }

        .registration-header p {
            opacity: 0.9;
            font-size: 1rem;
        }

        .registration-body {
            padding: 2rem;
        }

        .registration-form {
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
            font-weight: 500;
            color: var(--dark);
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .form-control {
            width: 100%;
            padding: 0.9rem 1rem;
            border: 1px solid #ddd;
            border-radius: var(--border-radius);
            font-size: 1rem;
            transition: var(--transition);
        }

        .form-control:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(76, 175, 80, 0.2);
        }

        .select-wrapper {
            position: relative;
        }

        .select-wrapper::after {
            content: "";
            position: absolute;
            top: 50%;
            right: 1rem;
            transform: translateY(-50%);
            width: 0;
            height: 0;
            border-left: 6px solid transparent;
            border-right: 6px solid transparent;
            border-top: 6px solid var(--gray);
            pointer-events: none;
        }

        select.form-control {
            appearance: none;
            background-color: white;
        }

        .btn-register {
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

        .btn-register:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.2);
        }

        .btn-register:active {
            transform: translateY(0);
        }

        .delivery-fields {
            display: grid;
            grid-template-columns: 1fr;
            gap: 1rem;
            padding: 1.5rem;
            background-color: var(--primary-light);
            border-radius: var(--border-radius);
            margin-top: 1rem;
            transition: var(--transition);
            overflow: hidden;
            max-height: 0;
            opacity: 0;
        }

        .delivery-fields.active {
            max-height: 500px;
            opacity: 1;
        }

        .delivery-header {
            display: flex;
            align-items: center;
            gap: 10px;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .delivery-header i {
            font-size: 1.2rem;
        }

        .delivery-header h3 {
            font-size: 1.2rem;
            font-weight: 600;
        }

        .registration-footer {
            text-align: center;
            padding: 1.5rem;
            background-color: var(--light);
            color: var(--gray);
            font-size: 0.9rem;
        }

        .registration-footer a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
        }

        .registration-footer a:hover {
            text-decoration: underline;
        }

        /* Responsive Design */
        @media (max-width: 576px) {
            .registration-container {
                max-width: 100%;
            }
            
            .registration-header {
                padding: 1.5rem;
            }
            
            .registration-body {
                padding: 1.5rem;
            }
            
            .delivery-fields {
                padding: 1rem;
            }
        }

        /* Form validation styles */
        .form-control:invalid {
            border-color: var(--danger);
        }

        .form-control:valid {
            border-color: #ccc;
        }

        .required::after {
            content: " *";
            color: var(--danger);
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

        /* Animation for showing delivery fields */
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .delivery-fields.active {
            animation: slideDown 0.5s ease forwards;
        }
    </style>
</head>
<body>
    <div class="registration-container">
        <div class="registration-card">
            <div class="registration-header">
                <div class="registration-icon">
                    <i class="fas fa-hand-holding-heart"></i>
                </div>
                <h1>Join LeftoverShare</h1>
                <p>Create your account and start making a difference</p>
            </div>
            
            <div class="registration-body">
                <form class="registration-form" action="RegisterServlet" method="post" id="registrationForm">
                    <div class="form-group">
                        <label for="roleSelect" class="required">
                            <i class="fas fa-user-tag"></i> Select Role:
                        </label>
                        <div class="select-wrapper">
                            <select name="role" id="roleSelect" class="form-control" required>
                                <option value="">Select Role</option>
                                <option value="user">User (Donor)</option>
                                <option value="ngo">NGO</option>
                                <option value="delivery">Delivery Partner</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="username" class="required">
                            <i class="fas fa-user"></i> Username:
                        </label>
                        <input type="text" name="username" id="username" class="form-control" placeholder="Choose a username" required>
                    </div>

                    <div class="form-group">
                        <label for="password" class="required">
                            <i class="fas fa-lock"></i> Password:
                        </label>
                        <input type="password" name="password" id="password" class="form-control" placeholder="Create a strong password" required>
                    </div>

                    <div class="form-group">
                        <label for="name" class="required">
                            <i class="fas fa-id-card"></i> Full Name:
                        </label>
                        <input type="text" name="name" id="name" class="form-control" placeholder="Your full name" required>
                    </div>

                    <div class="form-group">
                        <label for="phone" class="required">
                            <i class="fas fa-phone"></i> Phone Number:
                        </label>
                        <input type="text" name="phone" id="phone" class="form-control" placeholder="Your phone number" required>
                    </div>

                    <div class="form-group">
                        <label for="email" class="required">
                            <i class="fas fa-envelope"></i> Email Address:
                        </label>
                        <input type="email" name="email" id="email" class="form-control" placeholder="Your email address" required>
                    </div>

                    <!-- Delivery Partner Fields -->
                    <div id="deliveryFields" class="delivery-fields">
                        <div class="delivery-header">
                            <i class="fas fa-truck"></i>
                            <h3>Delivery Partner Information</h3>
                        </div>
                        
                        <div class="form-group">
                            <label for="vehicleNumber" class="required">
                                <i class="fas fa-car"></i> Vehicle Number:
                            </label>
                            <input type="text" name="vehicleNumber" id="vehicleNumber" class="form-control" placeholder="Your vehicle number">
                        </div>
                    </div>

                    <button type="submit" class="btn-register" id="registerBtn">
                        <i class="fas fa-user-plus"></i> Register
                    </button>
                </form>
            </div>
            
            <div class="registration-footer">
                <p>Already have an account? <a href="login.jsp">Sign in here</a></p>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const roleSelect = document.getElementById('roleSelect');
            const deliveryFields = document.getElementById('deliveryFields');
            const registrationForm = document.getElementById('registrationForm');
            const registerBtn = document.getElementById('registerBtn');
            
            // Toggle delivery fields based on role selection
            roleSelect.addEventListener('change', function() {
                if (this.value === 'delivery') {
                    deliveryFields.classList.add('active');
                    document.getElementById('vehicleNumber').required = true;
                } else {
                    deliveryFields.classList.remove('active');
                    document.getElementById('vehicleNumber').required = false;
                }
            });
            
            // Form submission
            registrationForm.addEventListener('submit', function(e) {
                // Validate form
                if (!this.checkValidity()) {
                    e.preventDefault();
                    // Show validation errors
                    const invalidFields = this.querySelectorAll(':invalid');
                    if (invalidFields.length > 0) {
                        invalidFields[0].focus();
                    }
                    return;
                }
                
                // Show loading state
                registerBtn.innerHTML = '<span class="loading"></span> Registering...';
                registerBtn.disabled = true;
            });
            
            // Password strength indicator (optional enhancement)
            const passwordInput = document.getElementById('password');
            passwordInput.addEventListener('input', function() {
                // Could add password strength meter here
            });
        });
    </script>
</body>
</html>