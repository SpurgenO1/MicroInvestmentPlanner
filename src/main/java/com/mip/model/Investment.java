package com.mip.model;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

public class Investment {
    private int id;
    private int userId;
    private String scheme;
    private double amount;
    private double currentValue;
    private LocalDate investmentDate;
    private String type;
    private double expectedReturnRate;
    
    public Investment() {}
    
    public Investment(int userId, String scheme, double amount, String type, double returnRate) {
        this.userId = userId;
        this.scheme = scheme;
        this.amount = amount;
        this.type = type;
        this.investmentDate = LocalDate.now();
        this.expectedReturnRate = returnRate;
        this.currentValue = calculateCurrentValue();
    }
    
    // Calculate current value with compound interest
    public double calculateCurrentValue() {
        long months = ChronoUnit.MONTHS.between(investmentDate, LocalDate.now());
        double monthlyRate = expectedReturnRate / 12 / 100;
        return amount * Math.pow(1 + monthlyRate, months);
    }
    
    // Calculate profit/loss
    public double getProfitLoss() {
        return currentValue - amount;
    }
    
    // Calculate ROI percentage
    public double getROIPercentage() {
        return ((currentValue - amount) / amount) * 100;
    }
    
    // Getters & Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public String getScheme() { return scheme; }
    public void setScheme(String scheme) { this.scheme = scheme; }
    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }
    public double getCurrentValue() { return currentValue; }
    public void setCurrentValue(double currentValue) { this.currentValue = currentValue; }
    public LocalDate getInvestmentDate() { return investmentDate; }
    public void setInvestmentDate(LocalDate investmentDate) { this.investmentDate = investmentDate; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public double getExpectedReturnRate() { return expectedReturnRate; }
    public void setExpectedReturnRate(double expectedReturnRate) { this.expectedReturnRate = expectedReturnRate; }
}