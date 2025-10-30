<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    // Check if user is logged in using session attributes from login
    Integer userId = (Integer) session.getAttribute("user_id");
    String userName = (String) session.getAttribute("user_name");
    String userEmail = (String) session.getAttribute("user_email");
    
    if (userId == null) {
        response.sendRedirect("login.jsp?error=Please login first");
        return;
    }

    // Database connection
    String dbURL = "jdbc:mysql://localhost:3306/investment_planner";
    String dbUser = "root";
    String dbPassword = "Nissia@99";
    
    // Initialize variables
    List<Map<String, Object>> investments = new ArrayList<>();
    double totalInvestment = 0.0;
    double totalCurrentValue = 0.0;
    double totalProfitLoss = 0.0;
    double overallROI = 0.0;
    Map<String, Double> investmentByType = new HashMap<>();
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        // Load JDBC driver and establish connection
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbURL, dbUser, dbPassword);
        
        // Fetch investments for the user
        String sql = "SELECT * FROM investments WHERE user_id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, Object> investment = new HashMap<>();
            investment.put("id", rs.getInt("id"));
            investment.put("scheme", rs.getString("scheme"));
            investment.put("type", rs.getString("type"));
            investment.put("amount", rs.getDouble("amount"));
            investment.put("current_value", rs.getDouble("current_value"));
            investment.put("return_rate", rs.getDouble("return_rate"));
            investment.put("investment_date", rs.getString("investment_date"));
            
            // Calculate profit/loss and ROI
            double amount = rs.getDouble("amount");
            double currentValue = rs.getDouble("current_value");
            double profitLoss = currentValue - amount;
            double roi = amount > 0 ? (profitLoss / amount) * 100 : 0;
            
            investment.put("profit_loss", profitLoss);
            investment.put("roi", roi);
            
            investments.add(investment);
            
            // Update totals
            totalInvestment += amount;
            totalCurrentValue += currentValue;
            totalProfitLoss += profitLoss;
            
            // Update investment by type
            String type = rs.getString("type");
            investmentByType.put(type, investmentByType.getOrDefault(type, 0.0) + currentValue);
        }
        
        // Calculate overall ROI
        overallROI = totalInvestment > 0 ? (totalProfitLoss / totalInvestment) * 100 : 0;
        
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>

<%!
    // Format currency method
    public String formatCurrency(Double amount) {
        if (amount == null) return "₹0";
        double amt = amount.doubleValue();
        if (amt >= 10000000) return String.format("₹%.2fCr", amt / 10000000);
        else if (amt >= 100000) return String.format("₹%.2fL", amt / 100000);
        else if (amt >= 1000) return String.format("₹%.2fK", amt / 1000);
        else return String.format("₹%.2f", amt);
    }
    
    // Helper methods for icons and colors
    public String getInvestmentIcon(String type) {
        if (type == null) return "fa-wallet";
        switch (type.toLowerCase()) {
            case "stocks": return "fa-chart-line";
            case "mutual funds": return "fa-chart-pie";
            case "fixed deposit": return "fa-piggy-bank";
            case "real estate": return "fa-home";
            case "crypto": return "fa-bitcoin";
            case "gold": return "fa-gem";
            default: return "fa-wallet";
        }
    }
    
    public String getTypeColor(String type) {
        if (type == null) return "#9CA3AF";
        switch (type.toLowerCase()) {
            case "stocks": return "#EF4444";
            case "mutual funds": return "#3B82F6";
            case "fixed deposit": return "#F59E0B";
            case "real estate": return "#10B981";
            case "crypto": return "#8B5CF6";
            case "gold": return "#F97316";
            default: return "#9CA3AF";
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Micro Investment Planner</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="bg-gray-900 min-h-screen">
    <!-- Navigation -->
    <nav class="bg-gray-800/80 backdrop-blur-lg border-b border-gray-700 sticky top-0 z-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex justify-between h-16">
                <div class="flex items-center">
                    <div class="flex-shrink-0 flex items-center">
                        <div class="w-10 h-10 bg-yellow-400 rounded-lg flex items-center justify-center">
                            <i class="fas fa-coins text-gray-900 text-lg"></i>
                        </div>
                        <span class="ml-3 text-white font-bold text-xl">Micro Investment Planner</span>
                    </div>
                    <div class="hidden md:ml-6 md:flex md:space-x-4">
                        <a href="dashboard.jsp" class="bg-gray-900 text-white px-3 py-2 rounded-md text-sm font-medium">Dashboard</a>
                        <a href="" class="text-gray-300 hover:bg-gray-700 hover:text-white px-3 py-2 rounded-md text-sm font-medium">Portfolio</a>
                        <a href="#" class="text-gray-300 hover:bg-gray-700 hover:text-white px-3 py-2 rounded-md text-sm font-medium">History</a>
                        <a href="#" class="text-gray-300 hover:bg-gray-700 hover:text-white px-3 py-2 rounded-md text-sm font-medium">Alerts</a>
                    </div>
                </div>
                <div class="flex items-center">
                    <div class="ml-3 relative">
                        <div class="flex items-center space-x-4">
                            <span class="text-gray-300">Welcome, <%= userName != null ? userName : "User" %></span>
                            <div class="relative">
                                <button type="button" class="bg-gray-700 flex text-sm rounded-full focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-offset-gray-800 focus:ring-white" id="user-menu-button">
                                    <div class="w-8 h-8 bg-yellow-400 rounded-full flex items-center justify-center">
                                        <i class="fas fa-user text-gray-900 text-sm"></i>
                                    </div>
                                </button>
                                <div class="origin-top-right absolute right-0 mt-2 w-48 rounded-md shadow-lg py-1 bg-gray-700 ring-1 ring-black ring-opacity-5 hidden" role="menu" id="user-menu">
                                    <a href="#" class="block px-4 py-2 text-sm text-gray-300 hover:bg-gray-600">Profile</a>
                                    <a href="#" class="block px-4 py-2 text-sm text-gray-300 hover:bg-gray-600">Settings</a>
                                    <a href="logout.jsp" class="block px-4 py-2 text-sm text-red-400 hover:bg-gray-600">Logout</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </nav>

    <div class="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
        <div class="px-4 py-6 sm:px-0">
            <!-- Welcome Section -->
            <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6 mb-6">
                <div class="flex flex-col md:flex-row md:items-center md:justify-between">
                    <div>
                        <h1 class="text-3xl font-bold text-white mb-2">Welcome back, <%= userName != null ? userName : "Investor" %>! 👋</h1>
                        <p class="text-gray-400">Here's your investment portfolio overview as of today</p>
                    </div>
                    <button onclick="openAddInvestmentModal()" class="mt-4 md:mt-0 bg-gradient-to-r from-yellow-400 to-yellow-500 text-gray-900 font-semibold py-3 px-6 rounded-lg hover:from-yellow-500 hover:to-yellow-600 transform hover:-translate-y-0.5 transition-all duration-200">
                        <i class="fas fa-plus mr-2"></i>Add Investment
                    </button>
                </div>
            </div>

            <!-- Stats Grid -->
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-6">
                <!-- Total Invested -->
                <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6 relative overflow-hidden">
                    <div class="absolute top-0 left-0 right-0 h-1 bg-gradient-to-r from-blue-500 to-purple-600"></div>
                    <div class="flex justify-between items-start">
                        <div>
                            <p class="text-gray-400 text-sm font-medium">Total Invested</p>
                            <p class="text-2xl font-bold text-white mt-2"><%= formatCurrency(totalInvestment) %></p>
                        </div>
                        <div class="w-12 h-12 bg-blue-500/20 rounded-lg flex items-center justify-center">
                            <i class="fas fa-wallet text-blue-400 text-xl"></i>
                        </div>
                    </div>
                </div>

                <!-- Current Value -->
                <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6 relative overflow-hidden">
                    <div class="absolute top-0 left-0 right-0 h-1 bg-gradient-to-r from-green-500 to-teal-600"></div>
                    <div class="flex justify-between items-start">
                        <div>
                            <p class="text-gray-400 text-sm font-medium">Current Value</p>
                            <p class="text-2xl font-bold text-white mt-2"><%= formatCurrency(totalCurrentValue) %></p>
                        </div>
                        <div class="w-12 h-12 bg-green-500/20 rounded-lg flex items-center justify-center">
                            <i class="fas fa-chart-line text-green-400 text-xl"></i>
                        </div>
                    </div>
                </div>

                <!-- Profit/Loss -->
                <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6 relative overflow-hidden">
                    <div class="absolute top-0 left-0 right-0 h-1 bg-gradient-to-r from-<%= totalProfitLoss >= 0 ? "green" : "red" %>-500 to-<%= totalProfitLoss >= 0 ? "teal" : "pink" %>-600"></div>
                    <div class="flex justify-between items-start">
                        <div>
                            <p class="text-gray-400 text-sm font-medium">Profit/Loss</p>
                            <p class="text-2xl font-bold <%= totalProfitLoss >= 0 ? "text-green-400" : "text-red-400" %> mt-2">
                                <%= totalProfitLoss >= 0 ? "+" : "-" %><%= formatCurrency(Math.abs(totalProfitLoss)) %>
                            </p>
                            <p class="text-sm <%= totalProfitLoss >= 0 ? "text-green-400" : "text-red-400" %> mt-1">
                                <i class="fas <%= totalProfitLoss >= 0 ? "fa-arrow-up" : "fa-arrow-down" %> mr-1"></i>
                                <%= String.format("%.2f%%", (totalInvestment > 0) ? (totalProfitLoss / totalInvestment) * 100 : 0) %>
                            </p>
                        </div>
                        <div class="w-12 h-12 bg-<%= totalProfitLoss >= 0 ? "green" : "red" %>-500/20 rounded-lg flex items-center justify-center">
                            <i class="fas <%= totalProfitLoss >= 0 ? "fa-arrow-up text-green-400" : "fa-arrow-down text-red-400" %> text-xl"></i>
                        </div>
                    </div>
                </div>

                <!-- Overall ROI -->
                <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6 relative overflow-hidden">
                    <div class="absolute top-0 left-0 right-0 h-1 bg-gradient-to-r from-purple-500 to-pink-600"></div>
                    <div class="flex justify-between items-start">
                        <div>
                            <p class="text-gray-400 text-sm font-medium">Overall ROI</p>
                            <p class="text-2xl font-bold <%= overallROI >= 0 ? "text-green-400" : "text-red-400" %> mt-2">
                                <%= String.format("%.2f%%", overallROI) %>
                            </p>
                        </div>
                        <div class="w-12 h-12 bg-purple-500/20 rounded-lg flex items-center justify-center">
                            <i class="fas fa-percentage text-purple-400 text-xl"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts and Investments Section -->
            <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
                <!-- Main Content -->
                <div class="lg:col-span-2 space-y-6">
                    <!-- Growth Chart -->
                    <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6">
                        <div class="flex justify-between items-center mb-6">
                            <h3 class="text-lg font-semibold text-white">Portfolio Growth</h3>
                            <div class="flex space-x-2">
                                <button class="px-3 py-1 text-xs bg-gray-700 text-white rounded-lg hover:bg-gray-600">1M</button>
                                <button class="px-3 py-1 text-xs bg-yellow-500 text-gray-900 rounded-lg">6M</button>
                                <button class="px-3 py-1 text-xs bg-gray-700 text-white rounded-lg hover:bg-gray-600">1Y</button>
                                <button class="px-3 py-1 text-xs bg-gray-700 text-white rounded-lg hover:bg-gray-600">All</button>
                            </div>
                        </div>
                        <div class="h-64">
                            <canvas id="growthChart"></canvas>
                        </div>
                    </div>

                    <!-- Investments Table -->
                    <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6">
                        <div class="flex justify-between items-center mb-6">
                            <h3 class="text-lg font-semibold text-white">Your Investments</h3>
                            <div class="flex items-center space-x-3">
                                <span class="bg-yellow-400 text-gray-900 px-3 py-1 rounded-full text-sm font-semibold">
                                    <%= investments.size() %> Investments
                                </span>
                                <div class="flex space-x-2">
                                    <button class="w-8 h-8 bg-gray-700 rounded-lg flex items-center justify-center hover:bg-gray-600">
                                        <i class="fas fa-filter text-gray-300 text-sm"></i>
                                    </button>
                                    <button class="w-8 h-8 bg-gray-700 rounded-lg flex items-center justify-center hover:bg-gray-600">
                                        <i class="fas fa-sort text-gray-300 text-sm"></i>
                                    </button>
                                </div>
                            </div>
                        </div>

                        <% if (!investments.isEmpty()) { %>
                            <div class="overflow-x-auto">
                                <table class="w-full">
                                    <thead>
                                        <tr class="text-left border-b border-gray-700">
                                            <th class="pb-3 text-gray-400 font-medium text-sm">Investment</th>
                                            <th class="pb-3 text-gray-400 font-medium text-sm">Type</th>
                                            <th class="pb-3 text-gray-400 font-medium text-sm">Invested</th>
                                            <th class="pb-3 text-gray-400 font-medium text-sm">Current</th>
                                            <th class="pb-3 text-gray-400 font-medium text-sm">P&L</th>
                                            <th class="pb-3 text-gray-400 font-medium text-sm">ROI</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Map<String, Object> inv : investments) { %>
                                            <tr class="border-b border-gray-700/50 hover:bg-gray-700/30">
                                                <td class="py-4">
                                                    <div class="flex items-center space-x-3">
                                                        <div class="w-10 h-10 bg-gray-700 rounded-lg flex items-center justify-center">
                                                            <i class="fas <%= getInvestmentIcon((String)inv.get("type")) %> text-yellow-400"></i>
                                                        </div>
                                                        <div>
                                                            <div class="text-white font-medium"><%= inv.get("scheme") %></div>
                                                            <div class="text-gray-400 text-sm"><%= inv.get("investment_date") %></div>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td class="py-4">
                                                    <span class="px-2 py-1 rounded-full text-xs font-medium" 
                                                          style="background: <%= getTypeColor((String)inv.get("type")) %>20; color: <%= getTypeColor((String)inv.get("type")) %>">
                                                        <%= inv.get("type") %>
                                                    </span>
                                                </td>
                                                <td class="py-4 text-white font-medium"><%= formatCurrency((Double)inv.get("amount")) %></td>
                                                <td class="py-4 text-white font-medium"><%= formatCurrency((Double)inv.get("current_value")) %></td>
                                                <td class="py-4">
                                                    <span class="font-medium <%= (Double)inv.get("profit_loss") >= 0 ? "text-green-400" : "text-red-400" %>">
                                                        <%= (Double)inv.get("profit_loss") >= 0 ? "+" : "-" %><%= formatCurrency(Math.abs((Double)inv.get("profit_loss"))) %>
                                                    </span>
                                                </td>
                                                <td class="py-4">
                                                    <span class="font-medium <%= (Double)inv.get("roi") >= 0 ? "text-green-400" : "text-red-400" %>">
                                                        <%= String.format("%.2f%%", (Double)inv.get("roi")) %>
                                                    </span>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        <% } else { %>
                            <div class="text-center py-12">
                                <div class="w-16 h-16 bg-gray-700 rounded-2xl flex items-center justify-center mx-auto mb-4">
                                    <i class="fas fa-inbox text-gray-400 text-2xl"></i>
                                </div>
                                <h4 class="text-gray-400 text-lg mb-2">No investments yet</h4>
                                <p class="text-gray-500 mb-6">Start building your portfolio by adding your first investment</p>
                                <button onclick="openAddInvestmentModal()" class="bg-gradient-to-r from-yellow-400 to-yellow-500 text-gray-900 font-semibold py-2 px-6 rounded-lg hover:from-yellow-500 hover:to-yellow-600 transform hover:-translate-y-0.5 transition-all duration-200">
                                    <i class="fas fa-plus mr-2"></i>Add First Investment
                                </button>
                            </div>
                        <% } %>
                    </div>
                </div>

                <!-- Sidebar -->
                <div class="space-y-6">
                    <!-- Quick Calculators -->
                    <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6">
                        <h4 class="text-lg font-semibold text-white mb-4">Quick Calculators</h4>
                        <div class="space-y-3">
                            <button onclick="openSIPModal()" class="w-full bg-gray-700/50 hover:bg-gray-600/50 border border-gray-600 rounded-lg p-3 text-left transition-all duration-200 hover:transform hover:-translate-y-0.5">
                                <div class="flex items-center space-x-3">
                                    <div class="w-8 h-8 bg-yellow-400/20 rounded-lg flex items-center justify-center">
                                        <i class="fas fa-calculator text-yellow-400 text-sm"></i>
                                    </div>
                                    <span class="text-white font-medium">SIP Calculator</span>
                                </div>
                            </button>
                            <button class="w-full bg-gray-700/50 hover:bg-gray-600/50 border border-gray-600 rounded-lg p-3 text-left transition-all duration-200 hover:transform hover:-translate-y-0.5">
                                <div class="flex items-center space-x-3">
                                    <div class="w-8 h-8 bg-blue-400/20 rounded-lg flex items-center justify-center">
                                        <i class="fas fa-chart-bar text-blue-400 text-sm"></i>
                                    </div>
                                    <span class="text-white font-medium">Lumpsum Calculator</span>
                                </div>
                            </button>
                            <button class="w-full bg-gray-700/50 hover:bg-gray-600/50 border border-gray-600 rounded-lg p-3 text-left transition-all duration-200 hover:transform hover:-translate-y-0.5">
                                <div class="flex items-center space-x-3">
                                    <div class="w-8 h-8 bg-green-400/20 rounded-lg flex items-center justify-center">
                                        <i class="fas fa-percentage text-green-400 text-sm"></i>
                                    </div>
                                    <span class="text-white font-medium">ROI Calculator</span>
                                </div>
                            </button>
                        </div>
                    </div>

                    <!-- Portfolio Breakdown -->
                    <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6">
                        <h4 class="text-lg font-semibold text-white mb-4">Portfolio Breakdown</h4>
                        <div class="space-y-4">
                            <% if (!investmentByType.isEmpty()) { %>
                                <% for (Map.Entry<String, Double> entry : investmentByType.entrySet()) { %>
                                    <div>
                                        <div class="flex justify-between text-sm mb-1">
                                            <span class="text-gray-400"><%= entry.getKey() %></span>
                                            <span class="text-white"><%= formatCurrency(entry.getValue()) %></span>
                                        </div>
                                        <%
                                            double percentage = (totalCurrentValue > 0) ? (entry.getValue() / totalCurrentValue) * 100 : 0;
                                        %>
                                        <div class="w-full bg-gray-700 rounded-full h-2">
                                            <div class="h-2 rounded-full" style="width: <%= percentage %>%; background: <%= getTypeColor(entry.getKey()) %>"></div>
                                        </div>
                                        <div class="flex justify-between text-xs text-gray-500 mt-1">
                                            <span><%= String.format("%.1f%%", percentage) %></span>
                                            <span><%= (int)percentage %>%</span>
                                        </div>
                                    </div>
                                <% } %>
                            <% } else { %>
                                <p class="text-gray-500 text-center py-4">No investments yet</p>
                            <% } %>
                        </div>
                    </div>

                    <!-- Quick Actions -->
                    <div class="bg-gray-800/50 backdrop-blur-lg rounded-2xl border border-gray-700 p-6">
                        <h4 class="text-lg font-semibold text-white mb-4">Quick Actions</h4>
                        <div class="space-y-3">
                            <button class="w-full bg-gray-700/50 hover:bg-gray-600/50 border border-gray-600 rounded-lg p-3 text-left transition-all duration-200">
                                <div class="flex items-center space-x-3">
                                    <i class="fas fa-download text-blue-400"></i>
                                    <span class="text-white">Export Report</span>
                                </div>
                            </button>
                            <button class="w-full bg-gray-700/50 hover:bg-gray-600/50 border border-gray-600 rounded-lg p-3 text-left transition-all duration-200">
                                <div class="flex items-center space-x-3">
                                    <i class="fas fa-bell text-yellow-400"></i>
                                    <span class="text-white">Set Alerts</span>
                                </div>
                            </button>
                            <button class="w-full bg-gray-700/50 hover:bg-gray-600/50 border border-gray-600 rounded-lg p-3 text-left transition-all duration-200">
                                <div class="flex items-center space-x-3">
                                    <i class="fas fa-sync text-green-400"></i>
                                    <span class="text-white">Refresh Data</span>
                                </div>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Add Investment Modal -->
    <div id="addInvestmentModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50 hidden">
        <div class="bg-gray-800 rounded-2xl border border-gray-700 w-full max-w-2xl">
            <div class="p-6 border-b border-gray-700">
                <div class="flex justify-between items-center">
                    <h3 class="text-xl font-semibold text-white">Add New Investment</h3>
                    <button onclick="closeAddInvestmentModal()" class="text-gray-400 hover:text-white">
                        <i class="fas fa-times text-xl"></i>
                    </button>
                </div>
            </div>
            <form id="addInvestmentForm" action="addInvestment.jsp" method="post" class="p-6">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
                    <div>
                        <label class="block text-sm font-medium text-gray-300 mb-2">Investment Name</label>
                        <input type="text" name="scheme" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" placeholder="e.g., Reliance Stocks" required>
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-gray-300 mb-2">Investment Type</label>
                        <select name="type" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" required>
                            <option value="">Select Type</option>
                            <option value="Stocks">Stocks</option>
                            <option value="Mutual Funds">Mutual Funds</option>
                            <option value="Fixed Deposit">Fixed Deposit</option>
                            <option value="Real Estate">Real Estate</option>
                            <option value="Crypto">Cryptocurrency</option>
                            <option value="Gold">Gold</option>
                        </select>
                    </div>
                </div>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
                    <div>
                        <label class="block text-sm font-medium text-gray-300 mb-2">Investment Amount (₹)</label>
                        <input type="number" name="amount" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" placeholder="Enter amount" step="0.01" min="100" required>
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-gray-300 mb-2">Expected Return Rate (%)</label>
                        <input type="number" name="return_rate" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" placeholder="Expected return" step="0.1" value="12" required>
                    </div>
                </div>
                <div class="mb-6">
                    <label class="block text-sm font-medium text-gray-300 mb-2">Investment Date</label>
                    <input type="date" name="investment_date" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>" required>
                </div>
                <div class="flex justify-end space-x-3">
                    <button type="button" onclick="closeAddInvestmentModal()" class="px-4 py-2 text-gray-300 hover:text-white border border-gray-600 rounded-lg hover:bg-gray-700 transition-colors">Cancel</button>
                    <button type="submit" class="px-4 py-2 bg-yellow-400 text-gray-900 font-semibold rounded-lg hover:bg-yellow-500 transition-colors">Add Investment</button>
                </div>
            </form>
        </div>
    </div>

    <!-- SIP Calculator Modal -->
    <div id="sipModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50 hidden">
        <div class="bg-gray-800 rounded-2xl border border-gray-700 w-full max-w-md">
            <div class="p-6 border-b border-gray-700">
                <div class="flex justify-between items-center">
                    <h3 class="text-xl font-semibold text-white">SIP Calculator</h3>
                    <button onclick="closeSIPModal()" class="text-gray-400 hover:text-white">
                        <i class="fas fa-times text-xl"></i>
                    </button>
                </div>
            </div>
            <div class="p-6">
                <div class="space-y-4">
                    <div>
                        <label class="block text-sm font-medium text-gray-300 mb-2">Monthly Investment (₹)</label>
                        <input type="number" id="sipAmount" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" value="5000" min="500">
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-gray-300 mb-2">Expected Annual Return (%)</label>
                        <input type="number" id="sipReturn" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" value="12" step="0.1">
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-gray-300 mb-2">Investment Period (Years)</label>
                        <input type="number" id="sipYears" class="w-full bg-gray-700 border border-gray-600 rounded-lg px-3 py-2 text-white focus:outline-none focus:ring-2 focus:ring-yellow-400 focus:border-transparent" value="10" min="1">
                    </div>
                </div>
                <div id="sipResult" class="mt-6 p-4 bg-gray-700 rounded-lg">
                    <h4 class="text-lg font-semibold text-white mb-3">Estimated Returns</h4>
                    <div class="space-y-2 text-sm">
                        <div class="flex justify-between">
                            <span class="text-gray-400">Total Investment:</span>
                            <span id="totalInvestment" class="text-white font-medium">₹0</span>
                        </div>
                        <div class="flex justify-between">
                            <span class="text-gray-400">Estimated Returns:</span>
                            <span id="estimatedReturns" class="text-white font-medium">₹0</span>
                        </div>
                        <div class="flex justify-between border-t border-gray-600 pt-2">
                            <span class="text-gray-400">Total Value:</span>
                            <span id="totalValue" class="text-yellow-400 font-bold">₹0</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Modal functions
        function openAddInvestmentModal() {
            document.getElementById('addInvestmentModal').classList.remove('hidden');
        }

        function closeAddInvestmentModal() {
            document.getElementById('addInvestmentModal').classList.add('hidden');
        }

        function openSIPModal() {
            document.getElementById('sipModal').classList.remove('hidden');
            calculateSIP();
        }

        function closeSIPModal() {
            document.getElementById('sipModal').classList.add('hidden');
        }

        // User menu toggle
        document.getElementById('user-menu-button').addEventListener('click', function() {
            const menu = document.getElementById('user-menu');
            menu.classList.toggle('hidden');
        });

        // Close modals on outside click
        document.addEventListener('click', function(event) {
            const addModal = document.getElementById('addInvestmentModal');
            const sipModal = document.getElementById('sipModal');
            const userMenu = document.getElementById('user-menu');
            const userButton = document.getElementById('user-menu-button');

            if (addModal && !addModal.contains(event.target) && !event.target.closest('button[onclick*="openAddInvestmentModal"]')) {
                addModal.classList.add('hidden');
            }

            if (sipModal && !sipModal.contains(event.target) && !event.target.closest('button[onclick*="openSIPModal"]')) {
                sipModal.classList.add('hidden');
            }

            if (userMenu && !userMenu.contains(event.target) && !userButton.contains(event.target)) {
                userMenu.classList.add('hidden');
            }
        });

        // SIP Calculator
        function calculateSIP() {
            const monthlyInvestment = parseFloat(document.getElementById('sipAmount').value) || 0;
            const annualReturn = parseFloat(document.getElementById('sipReturn').value) || 0;
            const years = parseFloat(document.getElementById('sipYears').value) || 0;
            
            const monthlyRate = annualReturn / 12 / 100;
            const months = years * 12;
            
            const futureValue = monthlyInvestment * ((Math.pow(1 + monthlyRate, months) - 1) / monthlyRate) * (1 + monthlyRate);
            const totalInvestment = monthlyInvestment * months;
            const estimatedReturns = futureValue - totalInvestment;
            
            document.getElementById('totalInvestment').textContent = '₹' + totalInvestment.toLocaleString('en-IN');
            document.getElementById('estimatedReturns').textContent = '₹' + estimatedReturns.toLocaleString('en-IN');
            document.getElementById('totalValue').textContent = '₹' + futureValue.toLocaleString('en-IN');
        }

        // Initialize SIP calculator events
        document.getElementById('sipAmount').addEventListener('input', calculateSIP);
        document.getElementById('sipReturn').addEventListener('input', calculateSIP);
        document.getElementById('sipYears').addEventListener('input', calculateSIP);

        // Initialize charts
        document.addEventListener('DOMContentLoaded', function() {
            // Growth Chart
            const growthCtx = document.getElementById('growthChart').getContext('2d');
            new Chart(growthCtx, {
                type: 'line',
                data: {
                    labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
                    datasets: [{
                        label: 'Portfolio Value',
                        data: [10000, 12000, 11500, 13500, 14000, 16000, 16500, 17000, 18500, 19000, 21000, 22000],
                        borderColor: '#f59e0b',
                        backgroundColor: 'rgba(245, 158, 11, 0.1)',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: false,
                            grid: {
                                color: 'rgba(255, 255, 255, 0.1)'
                            },
                            ticks: {
                                color: '#cbd5e1'
                            }
                        },
                        x: {
                            grid: {
                                color: 'rgba(255, 255, 255, 0.1)'
                            },
                            ticks: {
                                color: '#cbd5e1'
                            }
                        }
                    }
                }
            });
        });
    </script>
</body>
</html>