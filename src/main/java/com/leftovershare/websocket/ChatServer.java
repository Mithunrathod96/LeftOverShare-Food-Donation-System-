package com.leftovershare.websocket;

import jakarta.websocket.EndpointConfig;
import jakarta.websocket.HandshakeResponse;
import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.HandshakeRequest;
import jakarta.websocket.server.ServerEndpoint;
import jakarta.websocket.server.ServerEndpointConfig;

import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import com.leftovershare.utill.DBUtil;

import org.springframework.stereotype.Component;

@Component
@ServerEndpoint(value = "/chat", configurator = ChatServer.EndpointConfigurator.class)
public class ChatServer {

    // Store active user sessions
    private static final Map<String, Session> activeSessions = new ConcurrentHashMap<>();
    private String chatId;

    @OnOpen
    public void onOpen(Session session, EndpointConfig config) throws IOException {
        HttpSession httpSession = (HttpSession) config.getUserProperties().get("httpSession");

        if (httpSession != null) {
            chatId = (String) httpSession.getAttribute("chatId");
            if (chatId != null) {
                activeSessions.put(chatId, session);
                System.out.println("✅ Chat connected: " + chatId);
            }
        }
    }

    @OnMessage
    public void onMessage(String message, Session session) throws IOException {
        System.out.println("📩 Message from " + chatId + ": " + message);

        if (message.startsWith("TO:")) {
            String[] parts = message.split(":", 3);
            if (parts.length == 3) {
                String targetChatId = parts[1];  // e.g., NGO_3 or DP_5
                String msgBody = parts[2];

                // 🕒 Add timestamp to outgoing message
                String timestamp = java.time.LocalTime.now().withNano(0).toString(); // e.g., 14:32:10
                String formattedMessage = "FROM:" + chatId + ":" + msgBody + " [" + timestamp + "]";

                Session targetSession = activeSessions.get(targetChatId);
                if (targetSession != null && targetSession.isOpen()) {
                    targetSession.getBasicRemote().sendText(formattedMessage);
                    System.out.println("✅ Delivered to " + targetChatId);
                } else {
                    session.getBasicRemote().sendText("System: User not online.");
                    System.out.println("⚠️ " + targetChatId + " not online.");
                }

                // Store message in database with is_read = FALSE
                try (Connection con = DBUtil.getConnection()) {
                    PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO chat_messages (sender, receiver, message, timestamp, is_read) VALUES (?, ?, ?, CURRENT_TIMESTAMP, FALSE)"
                    );
                    ps.setString(1, chatId);
                    ps.setString(2, targetChatId);
                    ps.setString(3, msgBody);
                    ps.executeUpdate();
                    ps.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }

    @OnClose
    public void onClose(Session session) {
        if (chatId != null) {
            activeSessions.remove(chatId);
            System.out.println("❌ Chat disconnected: " + chatId);
        }
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        System.err.println("⚠️ Chat error for " + chatId + ": " + throwable.getMessage());
    }

    // ✅ Utility method for online status checks
    public static boolean isOnline(String chatId) {
        Session s = activeSessions.get(chatId);
        return s != null && s.isOpen();
    }

    // HttpSession injection
    public static class EndpointConfigurator extends ServerEndpointConfig.Configurator {
        @Override
        public void modifyHandshake(ServerEndpointConfig config, HandshakeRequest request, HandshakeResponse response) {
            HttpSession httpSession = (HttpSession) request.getHttpSession();
            config.getUserProperties().put("httpSession", httpSession);
        }
    }
}
