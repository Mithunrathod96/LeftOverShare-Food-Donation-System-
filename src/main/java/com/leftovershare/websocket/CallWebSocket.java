package com.leftovershare.websocket;

import java.io.IOException;
import java.io.StringReader;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import jakarta.json.Json;
import jakarta.json.JsonObject;
import jakarta.json.JsonReader;
import jakarta.websocket.CloseReason;
import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.ServerEndpoint;

import org.springframework.stereotype.Component;

@Component
@ServerEndpoint("/call")
public class CallWebSocket {

    private static final Map<String, Session> userSessions = new ConcurrentHashMap<>();
    private static final Map<Session, String> sessionToUser = new ConcurrentHashMap<>();

    @OnOpen
    public void onOpen(Session session) {
        System.out.println("[Call] Connected: " + session.getId());
    }

    @OnMessage
    public void onMessage(String message, Session session) {
        try (JsonReader reader = Json.createReader(new StringReader(message))) {
            JsonObject json = reader.readObject();
            String type = json.getString("type", "");

            switch (type) {
                case "register": {
                    String userId = json.getString("userId", null);
                    String role = json.getString("role", "unknown");

                    if (userId == null || !validateUser(userId, role, session)) {
                        sendError(session, "Invalid registration");
                        close(session);
                        return;
                    }

                    userSessions.put(userId, session);
                    sessionToUser.put(session, userId);
                    sendAck(session, "registered", userId);
                    break;
                }

                case "offer":
                case "answer":
                case "candidate":
                case "hangup": {
                    String from = sessionToUser.get(session);
                    String to = json.getString("to", null);
                    if (from == null || to == null) {
                        sendError(session, "Missing 'from' or 'to'");
                        return;
                    }

                    JsonObject enriched = Json.createObjectBuilder(json)
                            .add("from", from)
                            .build();

                    sendToUser(to, enriched);
                    break;
                }

                default:
                    sendError(session, "Unknown message type: " + type);
            }

        } catch (Exception e) {
            e.printStackTrace();
            sendError(session, "Malformed JSON or internal error");
        }
    }

    @OnClose
    public void onClose(Session session) {
        String userId = sessionToUser.remove(session);
        if (userId != null) {
            userSessions.remove(userId);
            System.out.println("[Call] Disconnected: " + userId);
        } else {
            System.out.println("[Call] Disconnected session: " + session.getId());
        }
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        System.err.println("[Call] Error in session " + (session != null ? session.getId() : "null") + ": " + throwable.getMessage());
    }

    private boolean validateUser(String userId, String role, Session session) {
        // TODO: Replace with your auth check:
        // - Verify session cookies / JWT / HttpSession binding
        // - Ensure userId belongs to logged-in principal
        return userId != null && !userId.isBlank();
    }

    private void sendToUser(String userId, JsonObject payload) throws IOException {
        Session target = userSessions.get(userId);
        if (target != null && target.isOpen()) {
            target.getBasicRemote().sendText(payload.toString());
        }
    }

    private void sendAck(Session session, String status, String userId) {
        try {
            JsonObject ack = Json.createObjectBuilder()
                    .add("type", "ack")
                    .add("status", status)
                    .add("userId", userId)
                    .build();
            session.getBasicRemote().sendText(ack.toString());
        } catch (IOException ignored) {}
    }

    private void sendError(Session session, String error) {
        try {
            JsonObject err = Json.createObjectBuilder()
                    .add("type", "error")
                    .add("message", error)
                    .build();
            session.getBasicRemote().sendText(err.toString());
        } catch (IOException ignored) {}
    }

    private void close(Session session) {
        try {
            session.close(new CloseReason(CloseReason.CloseCodes.VIOLATED_POLICY, "Invalid registration"));
        } catch (IOException ignored) {}
    }
}
