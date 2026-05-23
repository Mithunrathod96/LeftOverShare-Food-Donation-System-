package com.leftovershare.model;

import java.sql.Timestamp;

public class Donation {
    private int id;
    private String donorUsername;
    private String foodName;
    private String quantity;
    private String location;
    private Timestamp expiryTime;
    private String status;
    private String acceptedBy;
    private FoodCategory category; // NEW FIELD ✅

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getDonorUsername() { return donorUsername; }
    public void setDonorUsername(String donorUsername) { this.donorUsername = donorUsername; }

    public String getFoodName() { return foodName; }
    public void setFoodName(String foodName) { this.foodName = foodName; }

    public String getQuantity() { return quantity; }
    public void setQuantity(String quantity) { this.quantity = quantity; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public Timestamp getExpiryTime() { return expiryTime; }

    // Set expiry directly (in case you want custom override)
    public void setExpiryTime(Timestamp expiryTime) { 
        this.expiryTime = expiryTime; 
    }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getAcceptedBy() { return acceptedBy; }
    public void setAcceptedBy(String acceptedBy) { this.acceptedBy = acceptedBy; }

    public FoodCategory getCategory() { return category; }

    // When setting category → auto calculate expiry
    public void setCategory(FoodCategory category) {
        this.category = category;
        if (category != null) {
            this.expiryTime = category.calculateExpiry();
        }
    }
	
}
