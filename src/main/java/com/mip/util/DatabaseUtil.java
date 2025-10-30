package com.mip.util;

import com.mip.db.DBConnection;
import java.sql.*;

public class DatabaseUtil {
    
    /**
     * Check if database tables exist
     */
    public static boolean checkTablesExist() {
        String checkUsersTable = "SELECT 1 FROM users LIMIT 1";
        String checkInvestmentsTable = "SELECT 1 FROM investments LIMIT 1";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Test users table
            stmt.executeQuery(checkUsersTable);
            
            // Test investments table  
            stmt.executeQuery(checkInvestmentsTable);
            
            System.out.println("✅ Database tables exist and are accessible");
            return true;
            
        } catch (SQLException e) {
            System.err.println("❌ Database tables check failed: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Get table row counts for debugging
     */
    public static void printTableStats() {
        String countUsers = "SELECT COUNT(*) as count FROM users";
        String countInvestments = "SELECT COUNT(*) as count FROM investments";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            
            ResultSet rs1 = stmt.executeQuery(countUsers);
            if (rs1.next()) {
                System.out.println("👥 Users count: " + rs1.getInt("count"));
            }
            
            ResultSet rs2 = stmt.executeQuery(countInvestments);
            if (rs2.next()) {
                System.out.println("💰 Investments count: " + rs2.getInt("count"));
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Failed to get table stats: " + e.getMessage());
        }
    }
    
    /**
     * Initialize database with sample data if empty
     */
    public static void initializeSampleData() {
        if (!checkTablesExist()) {
            System.err.println("❌ Tables don't exist. Please run the SQL script first.");
            return;
        }
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Check if users table is empty
            ResultSet rs = stmt.executeQuery("SELECT COUNT(*) as count FROM users");
            if (rs.next() && rs.getInt("count") == 0) {
                System.out.println("📝 Initializing sample data...");
                
                // Insert sample users with hashed passwords (password = "password123")
                String insertUsers = """
                    INSERT INTO users (name, email, password, total_portfolio_value) VALUES 
                    ('John Investor', 'john@example.com', 'JDJiJDEyJEd4b0wuQm9UL1R1eVBuUGV1cHV1ZXVxZU9oOGJQL09jZUZ0VmVqWVFpSHppS3VpS2F1U202', 1500000.00),
                    ('Jane Trader', 'jane@example.com', 'JDJiJDEyJEd4b0wuQm9UL1R1eVBuUGV1cHV1ZXVxZU9oOGJQL09jZUZ0VmVqWVFpSHppS3VpS2F1U20y', 850000.00)
                    """;
                stmt.executeUpdate(insertUsers);
                
                // Insert sample investments
                String insertInvestments = """
                    INSERT INTO investments (user_id, scheme, amount, current_value, investment_date, type, expected_return_rate) VALUES 
                    (1, 'Reliance Industries Stocks', 500000, 650000, '2023-01-15', 'Stocks', 12.5),
                    (1, 'SBI Bluechip Fund', 300000, 350000, '2023-03-20', 'Mutual Funds', 11.2),
                    (1, 'HDFC Fixed Deposit', 200000, 220000, '2023-06-10', 'Fixed Deposit', 7.5),
                    (2, 'TCS Stocks', 400000, 480000, '2023-02-10', 'Stocks', 14.2),
                    (2, 'ICICI Prudential Fund', 250000, 285000, '2023-04-05', 'Mutual Funds', 10.8)
                    """;
                stmt.executeUpdate(insertInvestments);
                
                System.out.println("✅ Sample data initialized successfully");
            } else {
                System.out.println("✅ Database already contains data");
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Failed to initialize sample data: " + e.getMessage());
        }
    }
}