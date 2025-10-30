package com.mip.db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // Updated with proper database URL and configuration
    private static final String URL = "jdbc:mysql://localhost:3306/mipdb?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String USER = "root";
    private static final String PASS = "Nissia@99"; // ⚠️ CHANGE THIS TO YOUR MYSQL PASSWORD
    
    // Connection instance for reuse
    private static Connection connection = null;
    
    static {
        try {
            // Load MySQL JDBC Driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            System.out.println("✅ MySQL JDBC Driver Loaded Successfully");
        } catch (ClassNotFoundException e) {
            System.err.println("❌ MySQL JDBC Driver Not Found");
            e.printStackTrace();
            throw new RuntimeException("MySQL JDBC Driver not found", e);
        }
    }
    
    /**
     * Get database connection with proper error handling
     * @return Connection object
     */
    public static Connection getConnection() {
        try {
            if (connection == null || connection.isClosed()) {
                connection = DriverManager.getConnection(URL, USER, PASS);
                System.out.println("✅ Database Connection Established Successfully");
            }
        } catch (SQLException e) {
            System.err.println("❌ Database Connection Failed");
            System.err.println("URL: " + URL);
            System.err.println("User: " + USER);
            System.err.println("Error: " + e.getMessage());
            
            // Provide helpful error messages
            if (e.getMessage().contains("Access denied")) {
                System.err.println("💡 Solution: Check your MySQL username and password");
            } else if (e.getMessage().contains("Unknown database")) {
                System.err.println("💡 Solution: Create database 'mipdb' first in MySQL");
            } else if (e.getMessage().contains("Communications link failure")) {
                System.err.println("💡 Solution: Check if MySQL server is running on localhost:3306");
            }
            
            throw new RuntimeException("Failed to connect to database: " + e.getMessage(), e);
        }
        return connection;
    }
    
    /**
     * Close the database connection
     */
    public static void closeConnection() {
        try {
            if (connection != null && !connection.isClosed()) {
                connection.close();
                System.out.println("✅ Database Connection Closed");
            }
        } catch (SQLException e) {
            System.err.println("❌ Error closing database connection");
            e.printStackTrace();
        }
    }
    
    /**
     * Test database connection (useful for debugging)
     */
    public static boolean testConnection() {
        try (Connection testConn = DriverManager.getConnection(URL, USER, PASS)) {
            System.out.println("✅ Database Connection Test: SUCCESS");
            return true;
        } catch (SQLException e) {
            System.err.println("❌ Database Connection Test: FAILED");
            System.err.println("Error: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Get database information (for debugging)
     */
    public static void printDatabaseInfo() {
        try (Connection conn = getConnection()) {
            System.out.println("📊 Database Information:");
            System.out.println("   Database: " + conn.getCatalog());
            System.out.println("   URL: " + URL);
            System.out.println("   User: " + USER);
            System.out.println("   Auto Commit: " + conn.getAutoCommit());
            System.out.println("   Read Only: " + conn.isReadOnly());
        } catch (SQLException e) {
            System.err.println("❌ Failed to get database info: " + e.getMessage());
        }
    }
}