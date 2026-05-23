package com.leftovershare.model;

import java.sql.Timestamp;
import java.time.LocalDateTime;

public enum FoodCategory {
    FRUITS(6),      // expires in 6 hours
    MEALS(4),       // expires in 4 hours
    CRAVINGS(12),   // expires in 12 hours
    OTHERS(24);     // expires in 24 hours (default)

    private final int expiryHours;

    FoodCategory(int expiryHours) {
        this.expiryHours = expiryHours;
    }

    public Timestamp calculateExpiry() {
        LocalDateTime now = LocalDateTime.now();
        return Timestamp.valueOf(now.plusHours(expiryHours));
    }
}
