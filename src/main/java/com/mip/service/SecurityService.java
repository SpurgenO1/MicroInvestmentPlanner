package com.mip.service;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Base64;
import java.util.regex.Pattern;

public class SecurityService {
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@(.+)$");
    private static final Pattern PASSWORD_PATTERN = Pattern.compile("^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z]).{8,}$");
    
    public static String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hashedBytes = md.digest(password.getBytes());
            String hash = Base64.getEncoder().encodeToString(hashedBytes);
            System.out.println("🔐 Password hashed successfully");
            return hash;
        } catch (NoSuchAlgorithmException e) {
            System.err.println("❌ Password hashing failed");
            throw new RuntimeException("Password hashing failed", e);
        }
    }
    
    public static boolean verifyPassword(String password, String hashedPassword) {
        boolean verified = hashPassword(password).equals(hashedPassword);
        System.out.println(verified ? "🔓 Password verified" : "❌ Password verification failed");
        return verified;
    }
    
    public static boolean isValidEmail(String email) {
        return email != null && EMAIL_PATTERN.matcher(email).matches();
    }
    
    public static boolean isStrongPassword(String password) {
        return password != null && PASSWORD_PATTERN.matcher(password).matches();
    }
    
    // Generate investment ID
    public static String generateInvestmentId() {
        return "INV-" + System.currentTimeMillis() + "-" + (int)(Math.random() * 1000);
    }
}