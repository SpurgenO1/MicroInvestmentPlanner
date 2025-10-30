package com.mip.service;

public class ValidationService {
    
    public static boolean isValidInvestmentAmount(double amount) {
        return amount >= 100 && amount <= 10000000; // ₹100 to ₹1 crore
    }
    
    public static boolean isValidReturnRate(double rate) {
        return rate >= 0 && rate <= 50; // 0% to 50%
    }
    
    public static boolean isValidInvestmentType(String type) {
        return type != null && (type.equals("Stocks") || type.equals("Mutual Funds") || 
                               type.equals("Fixed Deposit") || type.equals("Real Estate") || 
                               type.equals("Crypto") || type.equals("Gold"));
    }
    
    public static String sanitizeInput(String input) {
        if (input == null) return "";
        return input.trim()
                   .replaceAll("<", "&lt;")
                   .replaceAll(">", "&gt;")
                   .replaceAll("\"", "&quot;")
                   .replaceAll("'", "&#x27;");
    }
    
    // Financial calculations validation
    public static boolean isValidSIPCalculation(double monthlyAmount, double expectedReturn, int years) {
        return monthlyAmount > 0 && expectedReturn >= 0 && years > 0 && years <= 50;
    }
}