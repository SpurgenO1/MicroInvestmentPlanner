package com.mip.servlet;

import com.mip.db.DBConnection;
import com.mip.util.DatabaseUtil;
import jakarta.servlet.annotation.WebServlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;


import java.io.IOException;
import java.time.LocalDate;
@WebServlet("/testdb")
public class TestDBServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html><head><title>Database Test</title>");
        out.println("<link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css' rel='stylesheet'>");
        out.println("</head><body class='bg-dark text-white'>");
        out.println("<div class='container mt-5'>");
        out.println("<h1 class='mb-4'>🧪 Database Connection Test</h1>");
        
        try {
            // Test 1: Basic connection
            out.println("<div class='card bg-secondary mb-3'>");
            out.println("<div class='card-body'>");
            out.println("<h5 class='card-title'>1. Basic Connection Test</h5>");
            
            Connection conn = DBConnection.getConnection();
            if (conn != null && !conn.isClosed()) {
                out.println("<span class='badge bg-success'>✅ SUCCESS</span>");
                out.println("<p class='mt-2'>Connected to database: " + conn.getCatalog() + "</p>");
            } else {
                out.println("<span class='badge bg-danger'>❌ FAILED</span>");
            }
            out.println("</div></div>");
            
            // Test 2: Table existence
            out.println("<div class='card bg-secondary mb-3'>");
            out.println("<div class='card-body'>");
            out.println("<h5 class='card-title'>2. Table Existence Check</h5>");
            
            boolean tablesExist = DatabaseUtil.checkTablesExist();
            if (tablesExist) {
                out.println("<span class='badge bg-success'>✅ SUCCESS</span>");
                out.println("<p class='mt-2'>All required tables exist</p>");
            } else {
                out.println("<span class='badge bg-danger'>❌ FAILED</span>");
                out.println("<p class='mt-2'>Tables are missing. Please run the SQL script.</p>");
            }
            out.println("</div></div>");
            
            // Test 3: Data check
            out.println("<div class='card bg-secondary mb-3'>");
            out.println("<div class='card-body'>");
            out.println("<h5 class='card-title'>3. Data Check</h5>");
            DatabaseUtil.printTableStats();
            out.println("</div></div>");
            
            // Initialize sample data button
            out.println("<div class='card bg-secondary'>");
            out.println("<div class='card-body text-center'>");
            out.println("<h5 class='card-title'>Initialize Sample Data</h5>");
            out.println("<button onclick=\"location.href='initdata'\" class='btn btn-warning'>Load Sample Data</button>");
            out.println("</div></div>");
            
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>");
            out.println("<h4>❌ Database Test Failed</h4>");
            out.println("<p>Error: " + e.getMessage() + "</p>");
            out.println("</div>");
            e.printStackTrace();
        }
        
        out.println("</div></body></html>");
    }
}