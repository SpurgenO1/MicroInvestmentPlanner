package com.mip.servlet;

import com.mip.dao.InvestmentDAO;
import com.mip.model.Investment;
import com.mip.model.User;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;


import java.io.IOException;
import java.time.LocalDate;
@jakarta.servlet.annotation.WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        User user = (User) session.getAttribute("user");
        InvestmentDAO investmentDAO = new InvestmentDAO();
        
        // Get all financial data
        List<Investment> investments = investmentDAO.getInvestments(user.getId());
        double totalInvestment = investmentDAO.getTotalInvestment(user.getId());
        double totalCurrentValue = investmentDAO.getTotalCurrentValue(user.getId());
        double totalProfitLoss = investmentDAO.getTotalProfitLoss(user.getId());
        double overallROI = investmentDAO.getOverallROI(user.getId());
        Map<String, Double> investmentByType = investmentDAO.getInvestmentByType(user.getId());
        
        // Set attributes for JSP
        request.setAttribute("investments", investments);
        request.setAttribute("totalInvestment", totalInvestment);
        request.setAttribute("totalCurrentValue", totalCurrentValue);
        request.setAttribute("totalProfitLoss", totalProfitLoss);
        request.setAttribute("overallROI", overallROI);
        request.setAttribute("investmentByType", investmentByType);
        
        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }
}