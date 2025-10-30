package com.mip.dao;

import com.mip.db.DBConnection;
import com.mip.model.Investment;
import java.sql.*;
import java.sql.Date;
import java.util.*;

public class InvestmentDAO {

    public boolean addInvestment(Investment inv) {
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "INSERT INTO investments(user_id, scheme, amount, current_value, investment_date, type, expected_return_rate) VALUES(?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, inv.getUserId());
            ps.setString(2, inv.getScheme());
            ps.setDouble(3, inv.getAmount());
            ps.setDouble(4, inv.getCurrentValue());
            ps.setDate(5, Date.valueOf(inv.getInvestmentDate()));
            ps.setString(6, inv.getType());
            ps.setDouble(7, inv.getExpectedReturnRate());
            
            boolean success = ps.executeUpdate() > 0;
            if (success) {
                updateUserPortfolioValue(inv.getUserId());
                System.out.println("✅ Investment added: " + inv.getScheme() + " - ₹" + inv.getAmount());
            }
            return success;
        } catch (Exception e) { 
            System.err.println("❌ Failed to add investment");
            e.printStackTrace();
            return false; 
        }
    }

    public List<Investment> getInvestments(int userId) {
        List<Investment> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT * FROM investments WHERE user_id = ? ORDER BY investment_date DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                Investment inv = new Investment();
                inv.setId(rs.getInt("id"));
                inv.setUserId(rs.getInt("user_id"));
                inv.setScheme(rs.getString("scheme"));
                inv.setAmount(rs.getDouble("amount"));
                inv.setCurrentValue(rs.getDouble("current_value"));
                inv.setInvestmentDate(rs.getDate("investment_date").toLocalDate());
                inv.setType(rs.getString("type"));
                inv.setExpectedReturnRate(rs.getDouble("expected_return_rate"));
                list.add(inv);
            }
            System.out.println("📊 Loaded " + list.size() + " investments for user " + userId);
        } catch (Exception e) { 
            System.err.println("❌ Failed to load investments");
            e.printStackTrace();
        }
        return list;
    }
    
    public double getTotalInvestment(int userId) {
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT SUM(amount) as total FROM investments WHERE user_id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total");
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return 0.0;
    }
    
    public double getTotalCurrentValue(int userId) {
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT SUM(current_value) as total FROM investments WHERE user_id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total");
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return 0.0;
    }
    
    public Map<String, Double> getInvestmentByType(int userId) {
        Map<String, Double> typeMap = new HashMap<>();
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT type, SUM(current_value) as total FROM investments WHERE user_id = ? GROUP BY type";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                typeMap.put(rs.getString("type"), rs.getDouble("total"));
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return typeMap;
    }
    
    public double getTotalProfitLoss(int userId) {
        double totalInvested = getTotalInvestment(userId);
        double totalCurrent = getTotalCurrentValue(userId);
        return totalCurrent - totalInvested;
    }
    
    public double getOverallROI(int userId) {
        double totalInvested = getTotalInvestment(userId);
        if (totalInvested == 0) return 0;
        return (getTotalProfitLoss(userId) / totalInvested) * 100;
    }
    
    private void updateUserPortfolioValue(int userId) {
        try (Connection conn = DBConnection.getConnection()) {
            double totalValue = getTotalCurrentValue(userId);
            String sql = "UPDATE users SET total_portfolio_value = ? WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setDouble(1, totalValue);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}