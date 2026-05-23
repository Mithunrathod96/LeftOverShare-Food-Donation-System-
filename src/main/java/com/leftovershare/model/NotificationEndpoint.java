package com.leftovershare.model;

import jakarta.websocket.*;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;
import java.util.concurrent.ConcurrentHashMap;
import java.util.Map;

import org.springframework.stereotype.Component;

@Component
@ServerEndpoint("/notifications/{userId}")
public class NotificationEndpoint {

    // Map of userId → WebSocket session
    private static final Map<Integer, Session> userSessionsById = new ConcurrentHashMap<>();

    @OnOpen
    public void onOpen(Session session, @PathParam("userId") int userId) {
        userSessionsById.put(userId, session);
        System.out.println("User connected: " + userId);
    }

    @OnClose
    public void onClose(@PathParam("userId") int userId) {
        userSessionsById.remove(userId);
        System.out.println("User disconnected: " + userId);
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        throwable.printStackTrace();
    }

    // Called by NotificationDAO to push a message to a specific user
    public static void pushToUser(int userId, String json) {
        Session session = userSessionsById.get(userId);
        if (session != null && session.isOpen()) {
            session.getAsyncRemote().sendText(json);
        }
    }
}