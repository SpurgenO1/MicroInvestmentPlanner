<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.security.MessageDigest" %>
<%@ page import="java.security.NoSuchAlgorithmException" %>
<%
    // Check if user is already logged in
    if (session.getAttribute("user_id") != null) {
        response.sendRedirect("dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Micro Investment Planner</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
</head>
<body class="bg-gradient-to-br from-gray-900 via-purple-900 to-gray-900 min-h-screen flex items-center justify-center">
    <!-- Floating Background Shapes -->
    <div class="fixed inset-0 overflow-hidden pointer-events-none">
        <div class="absolute w-20 h-20 bg-yellow-400/10 rounded-full top-1/4 left-1/4 animate-float"></div>
        <div class="absolute w-32 h-32 bg-purple-400/10 rounded-full top-3/4 right-1/4 animate-float animation-delay-2000"></div>
        <div class="absolute w-16 h-16 bg-blue-400/10 rounded-full bottom-1/4 left-1/3 animate-float animation-delay-4000"></div>
        <div class="absolute w-24 h-24 bg-green-400/10 rounded-full top-1/2 right-1/3 animate-float animation-delay-3000"></div>
    </div>

    <%
        // Database connection parameters
        String dbURL = "jdbc:mysql://localhost:3306/investment_planner";
        String dbUser = "root";
        String dbPassword = "Nissia@99";
        
        // Initialize variables
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String success = request.getParameter("success");
        String error = null;
        
        // Check if form was submitted
        if ("POST".equalsIgnoreCase(request.getMethod()) && name != null && email != null && password != null && confirmPassword != null) {
            
            // Validate passwords match
            if (!password.equals(confirmPassword)) {
                error = "Passwords do not match";
            } else if (password.length() < 6) {
                error = "Password must be at least 6 characters long";
            } else {
                Connection conn = null;
                PreparedStatement pstmt = null;
                PreparedStatement checkStmt = null;
                ResultSet rs = null;
                
                try {
                    // Load JDBC driver
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    
                    // Establish connection
                    conn = DriverManager.getConnection(dbURL, dbUser, dbPassword);
                    
                    // Check if email already exists
                    String checkSql = "SELECT id FROM users WHERE email = ?";
                    checkStmt = conn.prepareStatement(checkSql);
                    checkStmt.setString(1, email);
                    rs = checkStmt.executeQuery();
                    
                    if (rs.next()) {
                        error = "Email already registered. Please use a different email or login.";
                    } else {
                        // Hash the password
                        String hashedPassword = hashPassword(password);
                        
                        // Prepare SQL query for insertion
                        String insertSql = "INSERT INTO users (name, email, password) VALUES (?, ?, ?)";
                        pstmt = conn.prepareStatement(insertSql);
                        pstmt.setString(1, name);
                        pstmt.setString(2, email);
                        pstmt.setString(3, hashedPassword);
                        
                        // Execute insertion
                        int rowsAffected = pstmt.executeUpdate();
                        
                        if (rowsAffected > 0) {
                            // Registration successful - redirect to login with success message
                            response.sendRedirect("login.jsp?success=Registration successful! Please login with your credentials.");
                            return;
                        } else {
                            error = "Registration failed. Please try again.";
                        }
                    }
                } catch (ClassNotFoundException e) {
                    error = "Database driver not found: " + e.getMessage();
                } catch (SQLException e) {
                    error = "Database error: " + e.getMessage();
                } catch (Exception e) {
                    error = "Unexpected error: " + e.getMessage();
                } finally {
                    // Close resources
                    try {
                        if (rs != null) rs.close();
                        if (checkStmt != null) checkStmt.close();
                        if (pstmt != null) pstmt.close();
                        if (conn != null) conn.close();
                    } catch (SQLException e) {
                        e.printStackTrace();
                    }
                }
            }
        }
        
        // Get success/error parameters from URL
        success = request.getParameter("success");
        String errorParam = request.getParameter("error");
        if (errorParam != null) {
            error = errorParam;
        }
    %>
    
    <div class="w-full max-w-md mx-4">
        <div class="bg-white/10 backdrop-blur-lg rounded-2xl border border-white/20 shadow-2xl p-8 relative">
            <div class="text-center mb-8">
                <div class="w-16 h-16 bg-gradient-to-r from-purple-500 to-pink-500 rounded-2xl flex items-center justify-center mx-auto mb-4">
                    <i class="fas fa-user-plus text-2xl text-white"></i>
                </div>
                <h3 class="text-2xl font-bold text-white mb-2">Create Account</h3>
                <p class="text-gray-300">Join us to start your investment journey</p>
            </div>

            <!-- Display messages -->
            <% if (success != null) { %>
                <div class="bg-green-500/20 border border-green-500/50 rounded-lg p-4 mb-6">
                    <div class="flex items-center">
                        <i class="fas fa-check-circle text-green-400 mr-2"></i>
                        <span class="text-green-200"><%= success %></span>
                    </div>
                </div>
            <% } %>
            
            <% if (error != null) { %>
                <div class="bg-red-500/20 border border-red-500/50 rounded-lg p-4 mb-6">
                    <div class="flex items-center">
                        <i class="fas fa-exclamation-triangle text-red-400 mr-2"></i>
                        <span class="text-red-200"><%= error %></span>
                    </div>
                </div>
            <% } %>

            <form action="register.jsp" method="post" class="space-y-6" id="registerForm">
                <div>
                    <label class="block text-sm font-medium text-gray-300 mb-2">Full Name</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fas fa-user text-purple-400"></i>
                        </div>
                        <input type="text" name="name" class="bg-white/10 border border-white/20 text-white rounded-lg block w-full pl-10 pr-3 py-3 focus:outline-none focus:ring-2 focus:ring-purple-400 focus:border-transparent placeholder-gray-400" placeholder="Enter your full name" required value="<%= name != null ? name : "" %>">
                    </div>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-300 mb-2">Email Address</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fas fa-envelope text-purple-400"></i>
                        </div>
                        <input type="email" name="email" class="bg-white/10 border border-white/20 text-white rounded-lg block w-full pl-10 pr-3 py-3 focus:outline-none focus:ring-2 focus:ring-purple-400 focus:border-transparent placeholder-gray-400" placeholder="Enter your email" required value="<%= email != null ? email : "" %>">
                    </div>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-300 mb-2">Password</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fas fa-lock text-purple-400"></i>
                        </div>
                        <input type="password" name="password" id="password" class="bg-white/10 border border-white/20 text-white rounded-lg block w-full pl-10 pr-10 py-3 focus:outline-none focus:ring-2 focus:ring-purple-400 focus:border-transparent placeholder-gray-400" placeholder="Create a password" required minlength="6">
                        <button type="button" class="absolute inset-y-0 right-0 pr-3 flex items-center" onclick="togglePassword('password')">
                            <i class="fas fa-eye text-gray-400 hover:text-gray-300"></i>
                        </button>
                    </div>
                    <p class="text-xs text-gray-400 mt-1">Must be at least 6 characters long</p>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-300 mb-2">Confirm Password</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fas fa-lock text-purple-400"></i>
                        </div>
                        <input type="password" name="confirmPassword" id="confirmPassword" class="bg-white/10 border border-white/20 text-white rounded-lg block w-full pl-10 pr-10 py-3 focus:outline-none focus:ring-2 focus:ring-purple-400 focus:border-transparent placeholder-gray-400" placeholder="Confirm your password" required minlength="6">
                        <button type="button" class="absolute inset-y-0 right-0 pr-3 flex items-center" onclick="togglePassword('confirmPassword')">
                            <i class="fas fa-eye text-gray-400 hover:text-gray-300"></i>
                        </button>
                    </div>
                    <div id="passwordMatch" class="text-xs mt-1 hidden">
                        <i class="fas fa-check text-green-400 mr-1"></i>
                        <span class="text-green-400">Passwords match</span>
                    </div>
                    <div id="passwordMismatch" class="text-xs mt-1 hidden">
                        <i class="fas fa-times text-red-400 mr-1"></i>
                        <span class="text-red-400">Passwords do not match</span>
                    </div>
                </div>

                <!-- Terms and Conditions -->
                <div class="flex items-center">
                    <input type="checkbox" id="terms" name="terms" class="w-4 h-4 text-purple-600 bg-gray-700 border-gray-600 rounded focus:ring-purple-500 focus:ring-2" required>
                    <label for="terms" class="ml-2 text-sm text-gray-300">
                        I agree to the 
                        <a href="#" class="text-purple-400 hover:text-purple-300">Terms and Conditions</a>
                        and 
                        <a href="#" class="text-purple-400 hover:text-purple-300">Privacy Policy</a>
                    </label>
                </div>
                
                <button type="submit" class="w-full bg-gradient-to-r from-purple-500 to-pink-500 text-white font-bold py-3 px-4 rounded-lg hover:from-purple-600 hover:to-pink-600 transform hover:-translate-y-0.5 transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-purple-400 focus:ring-offset-2 focus:ring-offset-gray-900">
                    <i class="fas fa-user-plus mr-2"></i>Create Account
                </button>
            </form>

            <div class="text-center mt-6">
                <p class="text-gray-400">
                    Already have an account? 
                    <a href="login.jsp" class="text-purple-400 font-semibold hover:text-purple-300 transition-colors">Sign In</a>
                </p>
            </div>
        </div>
        
        <!-- Features Grid -->
        <div class="bg-white/10 backdrop-blur-lg rounded-2xl border border-white/20 p-6 mt-6">
            <h4 class="text-white font-semibold text-center mb-4">Why Join Us?</h4>
            <div class="grid grid-cols-2 gap-4 text-center">
                <div class="bg-white/5 rounded-lg p-3">
                    <div class="text-purple-400 mb-1"><i class="fas fa-chart-line"></i></div>
                    <div class="text-xs text-gray-300">Track Investments</div>
                </div>
                <div class="bg-white/5 rounded-lg p-3">
                    <div class="text-green-400 mb-1"><i class="fas fa-shield-alt"></i></div>
                    <div class="text-xs text-gray-300">Secure & Encrypted</div>
                </div>
                <div class="bg-white/5 rounded-lg p-3">
                    <div class="text-blue-400 mb-1"><i class="fas fa-calculator"></i></div>
                    <div class="text-xs text-gray-300">Smart Calculators</div>
                </div>
                <div class="bg-white/5 rounded-lg p-3">
                    <div class="text-yellow-400 mb-1"><i class="fas fa-mobile-alt"></i></div>
                    <div class="text-xs text-gray-300">Mobile Friendly</div>
                </div>
            </div>
        </div>
    </div>

    <style>
        @keyframes float {
            0%, 100% { transform: translateY(0px) rotate(0deg); }
            50% { transform: translateY(-20px) rotate(180deg); }
        }
        .animate-float {
            animation: float 6s ease-in-out infinite;
        }
        .animation-delay-2000 {
            animation-delay: 2s;
        }
        .animation-delay-3000 {
            animation-delay: 3s;
        }
        .animation-delay-4000 {
            animation-delay: 4s;
        }
    </style>

    <script>
        // Password visibility toggle
        function togglePassword(fieldId) {
            const field = document.getElementById(fieldId);
            const icon = field.parentNode.querySelector('i');
            
            if (field.type === 'password') {
                field.type = 'text';
                icon.classList.remove('fa-eye');
                icon.classList.add('fa-eye-slash');
            } else {
                field.type = 'password';
                icon.classList.remove('fa-eye-slash');
                icon.classList.add('fa-eye');
            }
        }

        // Password match validation
        document.addEventListener('DOMContentLoaded', function() {
            const password = document.getElementById('password');
            const confirmPassword = document.getElementById('confirmPassword');
            const matchMessage = document.getElementById('passwordMatch');
            const mismatchMessage = document.getElementById('passwordMismatch');

            function validatePasswordMatch() {
                if (password.value && confirmPassword.value) {
                    if (password.value === confirmPassword.value) {
                        matchMessage.classList.remove('hidden');
                        mismatchMessage.classList.add('hidden');
                        confirmPassword.classList.remove('border-red-500');
                        confirmPassword.classList.add('border-green-500');
                    } else {
                        matchMessage.classList.add('hidden');
                        mismatchMessage.classList.remove('hidden');
                        confirmPassword.classList.remove('border-green-500');
                        confirmPassword.classList.add('border-red-500');
                    }
                } else {
                    matchMessage.classList.add('hidden');
                    mismatchMessage.classList.add('hidden');
                    confirmPassword.classList.remove('border-red-500', 'border-green-500');
                }
            }

            password.addEventListener('input', validatePasswordMatch);
            confirmPassword.addEventListener('input', validatePasswordMatch);

            // Form submission validation
            document.getElementById('registerForm').addEventListener('submit', function(e) {
                if (password.value !== confirmPassword.value) {
                    e.preventDefault();
                    mismatchMessage.classList.remove('hidden');
                    confirmPassword.focus();
                }
                
                if (password.value.length < 6) {
                    e.preventDefault();
                    alert('Password must be at least 6 characters long');
                    password.focus();
                }
            });
        });
    </script>
    
    <%!
        // Method to hash password
        private String hashPassword(String password) {
            try {
                MessageDigest md = MessageDigest.getInstance("SHA-256");
                byte[] hash = md.digest(password.getBytes());
                StringBuilder hexString = new StringBuilder();
                for (byte b : hash) {
                    String hex = Integer.toHexString(0xff & b);
                    if (hex.length() == 1) hexString.append('0');
                    hexString.append(hex);
                }
                return hexString.toString();
            } catch (NoSuchAlgorithmException e) {
                throw new RuntimeException(e);
            }
        }
    %>
</body>
</html>