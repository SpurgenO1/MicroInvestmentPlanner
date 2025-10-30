package com.mip.servlet;

import com.mip.dao.InvestmentDAO;
import com.mip.model.Investment;
import com.mip.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;


import java.io.IOException;
import java.time.LocalDate;

@jakarta.servlet.annotation.WebServlet("/addInvestment")
public class AddInvestmentServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        User user = (User) session.getAttribute("user");
        String scheme = request.getParameter("scheme");
        String amountStr = request.getParameter("amount");
        String type = request.getParameter("type");
        String returnRateStr = request.getParameter("returnRate");
        String dateStr = request.getParameter("investmentDate");
        
        try {
            double amount = Double.parseDouble(amountStr);
            double returnRate = Double.parseDouble(returnRateStr);
            LocalDate investmentDate = dateStr != null ? LocalDate.parse(dateStr) : LocalDate.now();
            
            Investment investment = new Investment(user.getId(), scheme, amount, type, returnRate);
            investment.setInvestmentDate(investmentDate);
            
            InvestmentDAO dao = new InvestmentDAO();
            if (dao.addInvestment(investment)) {
                response.sendRedirect("dashboard?success=Investment added successfully");
            } else {
                response.sendRedirect("dashboard?error=Failed to add investment");
            }
        } catch (Exception e) {
            response.sendRedirect("dashboard?error=Invalid input data");
        }
    }
}