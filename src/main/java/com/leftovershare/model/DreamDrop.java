package com.leftovershare.model;

import java.sql.Date;

public class DreamDrop {
    private int id;
    private int userId;
    private String foodItem;
    private int quantity;
    private Date scheduledDate;
    private String location;
    private String status;
    private Integer claimedBy;

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getFoodItem() { return foodItem; }
    public void setFoodItem(String foodItem) { this.foodItem = foodItem; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public Date getScheduledDate() { return scheduledDate; }
    public void setScheduledDate(Date scheduledDate) { this.scheduledDate = scheduledDate; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Integer getClaimedBy() { return claimedBy; }
    public void setClaimedBy(Integer claimedBy) { this.claimedBy = claimedBy; }
}
