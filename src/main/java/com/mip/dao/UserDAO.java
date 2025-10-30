package com.mip.dao;

import com.mip.db.DBConnection;
import com.mip.model.User;
import com.mip.service.SecurityService;
import java.sql.*;

public class UserDAO {

    public boolean registerUser(User user) {
        if (!SecurityService.isValidEmail(user.getEmail()) || 
            !SecurityService.isStrongPassword(user.getPassword())) {
            System.err.println("❌ Invalid email or weak password");
            return false;
        }
        
        try (Connection conn = DBConnection.getConnection()) {
            // Check if email exists
            if (emailExists(user.getEmail())) {
                System.err.println("❌ Email already exists: " + user.getEmail());
                return false;
            }
            
            String sql = "INSERT INTO users(name, email, password, created_at, total_portfolio_value) VALUES(?, ?, ?, NOW(), ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, SecurityService.hashPassword(user.getPassword()));
            ps.setDouble(4, user.getTotalPortfolioValue());
            
            boolean success = ps.executeUpdate() > 0;
            System.out.println(success ? "✅ User registered successfully: " + user.getEmail() : "❌ User registration failed");
            return success;
        } catch (Exception e) {
            System.err.println("❌ Database error during registration");
            e.printStackTrace();
            return false;
        }
    }

    public User loginUser(String email, String password) {
        User user = null;
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT * FROM users WHERE email = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                String storedHash = rs.getString("password");
                if (SecurityService.verifyPassword(password, storedHash)) {
                    user = new User();
                    user.setId(rs.getInt("id"));
                    user.setName(rs.getString("name"));
                    user.setEmail(rs.getString("email"));
                    user.setTotalPortfolioValue(rs.getDouble("total_portfolio_value"));
                    user.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
                    System.out.println("✅ Login successful: " + user.getEmail());
                }
            }
        } catch (Exception e) { 
            System.err.println("❌ Database error during login");
            e.printStackTrace();
        }
        return user;
    }
    
    private boolean emailExists(String email) {
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT id FROM users WHERE email = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            return ps.executeQuery().next();
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean updatePortfolioValue(int userId, double newValue) {
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "UPDATE users SET total_portfolio_value = ? WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setDouble(1, newValue);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}