package com.leftovershare.services;

import java.sql.Connection;
import java.sql.SQLException;

import com.leftovershare.dao.NotificationDAO;
import com.leftovershare.model.Notification;

public class NotificationService {
    private final Connection conn;
    private final NotificationDAO dao;

    public NotificationService(Connection conn) {
        this.conn = conn;
        this.dao = new NotificationDAO(conn);
    }

    public void notifyUser(int userId, String title, String message, String link) throws SQLException {
        Notification n = new Notification();
        n.setUserId(userId);
        n.setTitle(title);
        n.setMessage(message);
        n.setLink(link);
        n.setStatus("UNREAD");
        dao.save(n); // insert; make sure this sets n.setId(...) if you need the id back

        // Build minimal JSON for the client
        String json = toJson(n);
        //NotificationEndpoint.pushToUser(userId, json);
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\","\\\\").replace("\"","\\\"").replace("\n"," ").replace("\r"," ");
    }

    private String toJson(Notification n) {
        return "{"
                + "\"id\":" + n.getId() + ","
                + "\"title\":\"" + esc(n.getTitle()) + "\","
                + "\"message\":\"" + esc(n.getMessage()) + "\","
                + "\"link\":\"" + esc(n.getLink()) + "\","
                + "\"status\":\"" + esc(n.getStatus()) + "\","
                + "\"createdAt\":\"" + (n.getCreatedAt() != null ? esc(n.getCreatedAt().toString()) : "") + "\""
                + "}";
    }
}
