<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("user_id");
    if (userId == null) {
        response.sendRedirect("login.jsp?error=Please login first");
        return;
    }

    // Get form parameters
    String scheme = request.getParameter("scheme");
    String type = request.getParameter("type");
    String amountStr = request.getParameter("amount");
    String returnRateStr = request.getParameter("return_rate");
    String investmentDate = request.getParameter("investment_date");

    if (scheme != null && type != null && amountStr != null && returnRateStr != null && investmentDate != null) {
        try {
            double amount = Double.parseDouble(amountStr);
            double returnRate = Double.parseDouble(returnRateStr);
            
            // Calculate current value based on return rate (simplified)
            double currentValue = amount * (1 + returnRate/100);
            
            // Database connection
            String dbURL = "jdbc:mysql://localhost:3306/investment_planner";
            String dbUser = "root";
            String dbPassword = "Nissia@99";
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(dbURL, dbUser, dbPassword);
            
            String sql = "INSERT INTO investments (user_id, scheme, type, amount, current_value, return_rate, investment_date) VALUES (?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setString(2, scheme);
            pstmt.setString(3, type);
            pstmt.setDouble(4, amount);
            pstmt.setDouble(5, currentValue);
            pstmt.setDouble(6, returnRate);
            pstmt.setString(7, investmentDate);
            
            pstmt.executeUpdate();
            
            pstmt.close();
            conn.close();
            
            response.sendRedirect("dashboard.jsp?success=Investment added successfully");
            return;
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard.jsp?error=Error adding investment: " + e.getMessage());
            return;
        }
    } else {
        response.sendRedirect("dashboard.jsp?error=Please fill all fields");
        return;
    }
%>