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
    <title>Login - Micro Investment Planner</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
</head>
<body class="bg-gradient-to-br from-gray-900 via-blue-900 to-gray-900 min-h-screen flex items-center justify-center">
    <!-- Floating Background Shapes -->
    <div class="fixed inset-0 overflow-hidden pointer-events-none">
        <div class="absolute w-20 h-20 bg-yellow-400/10 rounded-full top-1/4 left-1/4 animate-float"></div>
        <div class="absolute w-32 h-32 bg-yellow-400/10 rounded-full top-3/4 right-1/4 animate-float animation-delay-2000"></div>
        <div class="absolute w-16 h-16 bg-yellow-400/10 rounded-full bottom-1/4 left-1/3 animate-float animation-delay-4000"></div>
    </div>

    <%
        // Database connection parameters
        String dbURL = "jdbc:mysql://localhost:3306/investment_planner";
        String dbUser = "root";
        String dbPassword = "Nissia@99";
        
        // Initialize variables
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String success = request.getParameter("success");
        String error = null;
        
        // Check if form was submitted
        if ("POST".equalsIgnoreCase(request.getMethod()) && email != null && password != null) {
            Connection conn = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            
            try {
                // Load JDBC driver
                Class.forName("com.mysql.cj.jdbc.Driver");
                
                // Establish connection
                conn = DriverManager.getConnection(dbURL, dbUser, dbPassword);
                
                // Hash the password
                String hashedPassword = hashPassword(password);
                
                // Prepare SQL query
                String sql = "SELECT id, name, email FROM users WHERE email = ? AND password = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, email);
                pstmt.setString(2, hashedPassword);
                
                // Execute query
                rs = pstmt.executeQuery();
                
                if (rs.next()) {
                    // Login successful - set session attributes
                    session.setAttribute("user_id", rs.getInt("id"));
                    session.setAttribute("user_name", rs.getString("name"));
                    session.setAttribute("user_email", rs.getString("email"));
                    
                    // Redirect to dashboard
                    response.sendRedirect("dashboard.jsp");
                    return;
                } else {
                    // Login failed
                    error = "Invalid email or password";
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
                    if (pstmt != null) pstmt.close();
                    if (conn != null) conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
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
                <div class="w-16 h-16 bg-yellow-400 rounded-2xl flex items-center justify-center mx-auto mb-4">
                    <i class="fas fa-coins text-2xl text-gray-900"></i>
                </div>
                <h3 class="text-2xl font-bold text-white mb-2">Welcome Back</h3>
                <p class="text-gray-300">Sign in to access your investment portfolio</p>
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

            <form action="login.jsp" method="post" class="space-y-6">
                <div>
                    <label class="block text-sm font-medium text-gray-300 mb-2">Email Address</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fas fa-envelope text-yellow-400"></i>
                        </div>
                        <input type="email" name="email" class="bg-white/10 border border-white/20 text-white rounded-lg block w-full pl-10 pr-3 py-3 focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent placeholder-gray-400" placeholder="Enter your email" required value="<%= email != null ? email : "" %>">
                    </div>
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-300 mb-2">Password</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fas fa-lock text-yellow-400"></i>
                        </div>
                        <input type="password" name="password" class="bg-white/10 border border-white/20 text-white rounded-lg block w-full pl-10 pr-3 py-3 focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent placeholder-gray-400" placeholder="Enter your password" required>
                    </div>
                </div>
                
                <button type="submit" class="w-full bg-gradient-to-r from-yellow-400 to-yellow-500 text-gray-900 font-bold py-3 px-4 rounded-lg hover:from-yellow-500 hover:to-yellow-600 transform hover:-translate-y-0.5 transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:ring-offset-2 focus:ring-offset-gray-900">
                    <i class="fas fa-sign-in-alt mr-2"></i>Sign In to Dashboard
                </button>
            </form>

            <div class="text-center mt-6">
                <p class="text-gray-400">
                    Don't have an account? 
                    <a href="register.jsp" class="text-yellow-400 font-semibold hover:text-yellow-300 transition-colors">Create One</a>
                </p>
            </div>
        </div>
        
        <!-- Quick Stats -->
        <div class="bg-white/10 backdrop-blur-lg rounded-2xl border border-white/20 p-4 mt-6">
            <div class="grid grid-cols-3 gap-4 text-center">
                <div>
                    <div class="text-green-400 mb-1"><i class="fas fa-shield-alt"></i></div>
                    <div class="text-xs text-gray-400">Secure</div>
                </div>
                <div>
                    <div class="text-yellow-400 mb-1"><i class="fas fa-lock"></i></div>
                    <div class="text-xs text-gray-400">Encrypted</div>
                </div>
                <div>
                    <div class="text-blue-400 mb-1"><i class="fas fa-headset"></i></div>
                    <div class="text-xs text-gray-400">24/7 Support</div>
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
        .animation-delay-4000 {
            animation-delay: 4s;
        }
    </style>
    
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