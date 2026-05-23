package com.leftovershare.dao;

import java.sql.*;
import java.util.*;

import com.leftovershare.model.DreamDrop;

public class DreamDropDAO {
    private final Connection con;

    public DreamDropDAO(Connection con) {
        this.con = con;
    }

    public boolean createDreamDrop(DreamDrop drop) throws SQLException {
        String sql = "INSERT INTO leftover_share.dream_drops (user_id, food_item, quantity, scheduled_date, location) " +
                     "VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, drop.getUserId());
            ps.setString(2, drop.getFoodItem());
            ps.setInt(3, drop.getQuantity());
            ps.setDate(4, drop.getScheduledDate());
            ps.setString(5, drop.getLocation());
            return ps.executeUpdate() > 0;
        }
    }

    public List<DreamDrop> getAvailableDreamDropsForNGO() throws SQLException {
        String sql = "SELECT * FROM leftover_share.dream_drops WHERE status = 'SCHEDULED' AND claimed_by IS NULL";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            List<DreamDrop> list = new ArrayList<>();
            while (rs.next()) {
                list.add(extractDreamDrop(rs));
            }
            return list;
        }
    }

    private DreamDrop extractDreamDrop(ResultSet rs) throws SQLException {
        DreamDrop d = new DreamDrop();
        d.setId(rs.getInt("id"));
        d.setUserId(rs.getInt("user_id"));
        d.setFoodItem(rs.getString("food_item"));
        d.setQuantity(rs.getInt("quantity"));
        d.setScheduledDate(rs.getDate("scheduled_date"));
        d.setLocation(rs.getString("location"));
        d.setStatus(rs.getString("status"));

        int claimedBy = rs.getInt("claimed_by");
        d.setClaimedBy(rs.wasNull() ? null : claimedBy);

        return d;
    }

    public boolean claimDreamDrop(int dropId, int ngoId) throws SQLException {
        String sql = "UPDATE leftover_share.dream_drops " +
                     "SET status = 'CLAIMED', claimed_by = ? " +
                     "WHERE id = ? AND status = 'SCHEDULED' AND claimed_by IS NULL";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ngoId);
            ps.setInt(2, dropId);
            return ps.executeUpdate() > 0; // true if updated
        }
    }

    public boolean confirmDreamDrop(int dropId) throws SQLException {
        String sql = "UPDATE leftover_share.dream_drops " +
                     "SET status = 'CONFIRMED' " +
                     "WHERE id = ? AND status = 'CLAIMED'";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, dropId);
            return ps.executeUpdate() > 0;
        }
    }
}
