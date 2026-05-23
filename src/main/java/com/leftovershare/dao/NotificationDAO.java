package com.leftovershare.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import com.leftovershare.model.Notification;
import com.leftovershare.model.NotificationEndpoint;
import com.leftovershare.utill.DBUtil;
public class NotificationDAO {
    private final Connection conn;

    public NotificationDAO(Connection conn) {	
        this.conn = conn;
    }

    // === UNREAD notifications for a user (by user_id) ===
    public List<Notification> findUnreadByUser(int userId) throws SQLException {
        String sql = "SELECT * FROM leftover_share.notifications " +
                     "WHERE user_id=? AND status='UNREAD' " +
                     "ORDER BY created_at DESC";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return mapAll(rs);
            }
        }
    }

    // ✅ Static helper for servlet use
    public static List<Notification> getUnreadNotificationsByUserId(int userId) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            NotificationDAO dao = new NotificationDAO(conn);
            return dao.findUnreadByUser(userId);
        }
    }

    // === other existing methods unchanged ===
    public List<Notification> findRecentByUser(int userId, int limit) throws SQLException {
        String sql = "SELECT * FROM leftover_share.notifications " +
                     "WHERE user_id=? ORDER BY created_at DESC LIMIT ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                return mapAll(rs);
            }
        }
    }

    public List<Notification> findByUserPaged(int userId, int offset, int limit) throws SQLException {
        String sql = "SELECT * FROM leftover_share.notifications " +
                     "WHERE user_id=? ORDER BY created_at DESC LIMIT ? OFFSET ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                return mapAll(rs);
            }
        }
    }

    public void markAllRead(int userId) throws SQLException {
        String sql = "UPDATE leftover_share.notifications " +
                     "SET status='READ', read_at=NOW() " +
                     "WHERE user_id=? AND status='UNREAD'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    public void markAsRead(int notificationId) throws SQLException {
        String sql = "UPDATE leftover_share.notifications " +
                     "SET status='READ', read_at=NOW() WHERE id=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, notificationId);
            ps.executeUpdate();
        }
    }

    public void delete(int notificationId) throws SQLException {
        String sql = "DELETE FROM leftover_share.notifications WHERE id=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, notificationId);
            ps.executeUpdate();
        }
    }

    public void deleteAllByUser(int userId) throws SQLException {
        String sql = "DELETE FROM leftover_share.notifications WHERE user_id=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    public int countUnread(int userId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM leftover_share.notifications " +
                     "WHERE user_id=? AND status='UNREAD'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
                return 0;
            }
        }
    }

    public List<Notification> findRecentByUsername(String username, int limit) throws SQLException {
        String sql = "SELECT n.* FROM leftover_share.notifications n " +
                     "JOIN leftover_share.users u ON n.user_id = u.id " +
                     "WHERE u.username=? ORDER BY n.created_at DESC LIMIT ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                return mapAll(rs);
            }
        }
    }

    public void saveByUsername(String username, String title, String message, String link) throws SQLException {
        int userId = -1;
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT id FROM leftover_share.users WHERE username=?")) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    userId = rs.getInt("id");
                }
            }
        }
        if (userId == -1) {
            throw new SQLException("No user found for username: " + username);
        }

        Notification n = new Notification();
        n.setUserId(userId);
        n.setTitle(title);
        n.setMessage(message);
        n.setLink(link);
        n.setStatus("UNREAD");
        save(n); // will also push via WebSocket
    }

    public void save(Notification n) throws SQLException {
        String sql = "INSERT INTO leftover_share.notifications " +
                     "(user_id, title, message, link, status) VALUES (?,?,?,?,?)";
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, n.getUserId());
            ps.setString(2, n.getTitle());
            ps.setString(3, n.getMessage());
            ps.setString(4, n.getLink());
            ps.setString(5, n.getStatus());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) n.setId(rs.getInt(1));
            }
        }

        // still supports WebSocket push if available
        String json = "{"
                + "\"id\":" + n.getId() + ","
                + "\"title\":\"" + escapeForJson(n.getTitle()) + "\","
                + "\"message\":\"" + escapeForJson(n.getMessage()) + "\","
                + "\"status\":\"" + escapeForJson(n.getStatus()) + "\","
                + "\"link\":\"" + escapeForJson(n.getLink() == null ? "" : n.getLink()) + "\""
                + "}";

        NotificationEndpoint.pushToUser(n.getUserId(), json);
    }

    // === Static shorthand for simple badge/alerts ===
    public static void send(int userId, String title, String message) {
        try (Connection conn = DBUtil.getConnection()) {
            Notification n = new Notification();
            n.setUserId(userId);
            n.setTitle(title);
            n.setMessage(message);
            n.setLink(null);
            n.setStatus("UNREAD");

            NotificationDAO dao = new NotificationDAO(conn);
            dao.save(n); // ✅ reuse save() instead of duplicate insert
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private String escapeForJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }

    private List<Notification> mapAll(ResultSet rs) throws SQLException {
        List<Notification> list = new ArrayList<>();
        while (rs.next()) {
            Notification n = new Notification();
            n.setId(rs.getInt("id"));
            n.setUserId(rs.getInt("user_id"));
            n.setTitle(rs.getString("title"));
            n.setMessage(rs.getString("message"));
            n.setLink(rs.getString("link"));
            n.setStatus(rs.getString("status"));
            n.setCreatedAt(rs.getTimestamp("created_at"));
            n.setReadAt(rs.getTimestamp("read_at"));
            list.add(n);
        }
        return list;
    }

	public void saveForNGOs(String string, String string2, String string3) {
		// TODO Auto-generated method stub
		
	}
    
}
