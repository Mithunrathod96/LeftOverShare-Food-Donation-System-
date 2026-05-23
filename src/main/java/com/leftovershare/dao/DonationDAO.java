package com.leftovershare.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.leftovershare.model.Donation;
import com.leftovershare.model.DreamDrop;
import com.leftovershare.model.FoodCategory;
import com.leftovershare.utill.DBUtil;

public class DonationDAO {

    private final Connection con;

    public DonationDAO(Connection con) {
        this.con = con;
    }

    public boolean createDonation(Donation donation) throws SQLException {
        String sql = "INSERT INTO donations (donor_username, food_name, quantity, location, expiry_time, status, category) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, donation.getDonorUsername());
            ps.setString(2, donation.getFoodName());
            ps.setString(3, donation.getQuantity());
            ps.setString(4, donation.getLocation());
            ps.setTimestamp(5, donation.getExpiryTime());
            ps.setString(6, donation.getStatus());
            ps.setString(7, donation.getCategory() != null ? donation.getCategory().name() : null);
            return ps.executeUpdate() > 0;
        }
    }

    

    public List<Donation> getAvailableDonationsForNGO() throws SQLException {
        String sql = "SELECT * FROM donations WHERE status = 'SCHEDULED' AND accepted_by IS NULL";
        List<Donation> list = new ArrayList<>();
        try (Statement stmt = con.createStatement(); ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(extractDonation(rs));
            }
        }
        return list;
    }

    public boolean acceptDonation(int donationId, String ngoUsername) throws SQLException {
        String sql = "UPDATE donations SET status = 'CLAIMED', accepted_by = ? WHERE id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ngoUsername);
            ps.setInt(2, donationId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Donation> getDonationsByDonor(String donorUsername) throws SQLException {
        String sql = "SELECT * FROM donations WHERE donor_username = ?";
        List<Donation> list = new ArrayList<>();
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, donorUsername);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(extractDonation(rs));
                }
            }
        }
        return list;
    }

    public List<Donation> getAcceptedDonationsByNGO(String ngoUsername) throws SQLException {
        String sql = "SELECT * FROM donations WHERE accepted_by = ?";
        List<Donation> list = new ArrayList<>();
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ngoUsername);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(extractDonation(rs));
                }
            }
        }
        return list;
    }

    public List<DreamDrop> getAvailableDreamDropsForNGO() throws SQLException {
        String sql = "SELECT * FROM leftover_share.dream_drops WHERE status = 'SCHEDULED' AND claimed_by IS NULL";
        try (Statement stmt = con.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            List<DreamDrop> list = new ArrayList<>();
            while (rs.next()) {
                DreamDrop d = extractDreamDrop(rs);
                list.add(d);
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
        if (rs.wasNull()) {
            d.setClaimedBy(null); // Assuming claimedBy is Integer wrapper in DreamDrop class
        } else {
            d.setClaimedBy(claimedBy);
        }
        return d;
    }
    private Donation extractDonation(ResultSet rs) throws SQLException {
        Donation d = new Donation();
        d.setId(rs.getInt("id"));
        d.setDonorUsername(rs.getString("donor_username"));
        d.setFoodName(rs.getString("food_name"));
        d.setQuantity(rs.getString("quantity"));
        d.setLocation(rs.getString("location"));
        d.setExpiryTime(rs.getTimestamp("expiry_time"));
        d.setStatus(rs.getString("status"));
        d.setAcceptedBy(rs.getString("accepted_by"));

        String categoryStr = rs.getString("category");
        if (categoryStr != null) {
            d.setCategory(FoodCategory.valueOf(categoryStr));
        }

        return d;
    }
    public boolean markDonationCompleted(int donationId) throws Exception {
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "UPDATE donations SET status='COMPLETED' WHERE id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, donationId);
            return ps.executeUpdate() > 0;
        }
    }


}
