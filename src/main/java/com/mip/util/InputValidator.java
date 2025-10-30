package com.mip.util;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;

public class InputValidator {
    
    public static boolean isValidName(String name) {
        return name != null && name.matches("[a-zA-Z ]{2,50}");
    }
    
    public static boolean isValidPassword(String password) {
        return password != null && password.length() >= 6;
    }
    
    public static boolean isValidAmount(double amount) {
        return amount > 0 && amount <= 10000000; // 1 crore max
    }
    
    public static boolean isValidReturnRate(double rate) {
        return rate >= 0 && rate <= 100;
    }
    
    public static boolean isValidDate(String dateStr) {
        try {
            LocalDate.parse(dateStr);
            return true;
        } catch (DateTimeParseException e) {
            return false;
        }
    }
    
    public static String formatCurrency(double amount) {
        if (amount >= 10000000) {
            return String.format("₹%.2fCr", amount / 10000000);
        } else if (amount >= 100000) {
            return String.format("₹%.2fL", amount / 100000);
        } else if (amount >= 1000) {
            return String.format("₹%.2fK", amount / 1000);
        } else {
            return String.format("₹%.2f", amount);
        }
    }
    
    public static String formatPercentage(double value) {
        return String.format("%.2f%%", value);
    }
}