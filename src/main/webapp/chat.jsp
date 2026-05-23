<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.sql.*, com.leftovershare.utill.DBUtil, java.util.*" %>
<%
    if (session == null || session.getAttribute("chatId") == null) {
        response.sendRedirect("index.jsp?error=Please+login+first");
        return;
    }
    String chatId = (String) session.getAttribute("chatId");
    String role = (String) session.getAttribute("role");
    String targetId = null;
    String ngoId = request.getParameter("ngoId");
    String deliveryId = request.getParameter("deliveryId");

    if (ngoId != null) {
        targetId = "NGO_" + ngoId; 
    } else if (deliveryId != null) {
        targetId = "DP_" + deliveryId;
    }

    if (targetId == null) {
        String donationIdStr = request.getParameter("donationId");
        if (donationIdStr != null) {
            try {
                int donationId = Integer.parseInt(donationIdStr);
                Connection con = DBUtil.getConnection();
                PreparedStatement ps = con.prepareStatement(
                    "SELECT accepted_by, delivery_partner_id FROM donations WHERE id=?");
                ps.setInt(1, donationId);
                ResultSet rs = ps.executeQuery();

                if (rs.next()) {
                    if ("ngo".equalsIgnoreCase(role)) {
                        int dpId = rs.getInt("delivery_partner_id");
                        if (dpId > 0) targetId = "DP_" + dpId;
                    } else if ("delivery".equalsIgnoreCase(role)) {
                        String ngoUsername = rs.getString("accepted_by");
                        if (ngoUsername != null) {
                            PreparedStatement ps2 = con.prepareStatement(
                                "SELECT id FROM users WHERE username=? AND role='NGO'");
                            ps2.setString(1, ngoUsername);
                            ResultSet rs2 = ps2.executeQuery();
                            if (rs2.next()) {
                                targetId = "NGO_" + rs2.getInt("id");
                            }
                            rs2.close();
                            ps2.close();
                        }
                    }
                }
                rs.close();
                ps.close();
                con.close();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }
    }

    // Fetch only the last 50 messages from DB
    List<String> previousMessages = new ArrayList<>();
    try (Connection con = DBUtil.getConnection()) {
        PreparedStatement ps = con.prepareStatement(
            "SELECT sender, receiver, message, timestamp FROM chat_messages " +
            "WHERE (sender=? AND receiver=?) OR (sender=? AND receiver=?) " +
            "ORDER BY timestamp DESC LIMIT 50"
        );
        ps.setString(1, chatId);
        ps.setString(2, (targetId != null ? targetId : ""));
        ps.setString(3, (targetId != null ? targetId : ""));
        ps.setString(4, chatId);
        ResultSet rs = ps.executeQuery();
        LinkedList<String> tempList = new LinkedList<>();
        while (rs.next()) {
            String sender = rs.getString("sender");
            String text = rs.getString("message");
            Timestamp ts = rs.getTimestamp("timestamp");
            String time = (ts != null) ? new java.text.SimpleDateFormat("HH:mm").format(ts) : "";

            if (sender.equals(chatId)) {
                tempList.addFirst("<div class='message self'><div class='message-content'><div class='message-text'>" + text + "</div><div class='message-time'>" + time + "</div></div></div>");
            } else {
                tempList.addFirst("<div class='message other'><div class='message-sender'>" + sender + "</div><div class='message-content'><div class='message-text'>" + text + "</div><div class='message-time'>" + time + "</div></div></div>");
            }
        }
        previousMessages.addAll(tempList);
        rs.close();
        ps.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<%
    // Mark incoming messages as read
    try (Connection con = DBUtil.getConnection()) {
        PreparedStatement markRead = con.prepareStatement(
            "UPDATE chat_messages SET is_read=TRUE WHERE receiver=? AND sender=? AND is_read=FALSE"
        );
        markRead.setString(1, chatId);
        markRead.setString(2, targetId);
        markRead.executeUpdate();
        markRead.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Live Chat | LeftoverShare</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-color: #4CAF50;
            --primary-light: #E8F5E9;
            --secondary-color: #2196F3;
            --secondary-light: #E3F2FD;
            --dark-color: #333;
            --light-color: #fff;
            --grey-light: #f5f5f5;
            --grey: #e0e0e0;
            --grey-dark: #9e9e9e;
            --success: #4CAF50;
            --error: #f44336;
            --warning: #ff9800;
            --border-radius: 12px;
            --shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, var(--primary-light) 0%, var(--secondary-light) 100%);
            color: var(--dark-color);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .chat-container {
            width: 100%;
            max-width: 900px;
            height: 90vh;
            background: var(--light-color);
            border-radius: var(--border-radius);
            overflow: hidden;
            display: flex;
            flex-direction: column;
            box-shadow: var(--shadow);
        }

        .chat-header {
            background: linear-gradient(to right, var(--primary-color), var(--secondary-color));
            color: var(--light-color);
            padding: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid var(--grey);
        }

        .chat-header h2 {
            font-weight: 600;
            font-size: 1.5rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .chat-header h2 i {
            font-size: 1.3rem;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 10px;
            background: rgba(255, 255, 255, 0.2);
            padding: 8px 15px;
            border-radius: 20px;
        }

        .user-info i {
            font-size: 1.1rem;
        }

        .chat-main {
            display: flex;
            flex: 1;
            overflow: hidden;
        }

        .sidebar {
            width: 250px;
            background: var(--grey-light);
            padding: 20px;
            border-right: 1px solid var(--grey);
            display: flex;
            flex-direction: column;
        }

        .sidebar-title {
            font-size: 1.1rem;
            margin-bottom: 15px;
            color: var(--dark-color);
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .target-input {
            margin-bottom: 20px;
        }

        .target-input input {
            width: 100%;
            padding: 12px 15px;
            border: 1px solid var(--grey);
            border-radius: var(--border-radius);
            font-size: 0.9rem;
            transition: var(--transition);
        }

        .target-input input:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 2px rgba(76, 175, 80, 0.2);
        }

        .online-users {
            margin-top: 20px;
        }

        .user-list {
            list-style: none;
            margin-top: 10px;
        }

        .user-item {
            padding: 10px;
            border-radius: var(--border-radius);
            margin-bottom: 8px;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .user-item:hover {
            background: var(--grey);
        }

        .user-item.active {
            background: var(--primary-light);
            color: var(--primary-color);
            font-weight: 500;
        }

        .user-item i {
            font-size: 0.9rem;
        }

        .chat-content {
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        .messages-container {
            flex: 1;
            padding: 20px;
            overflow-y: auto;
            background: var(--light-color);
            display: flex;
            flex-direction: column;
            gap: 15px;
        }

        .message {
            display: flex;
            max-width: 80%;
        }

        .message.self {
            align-self: flex-end;
        }

        .message.other {
            align-self: flex-start;
        }

        .message-sender {
            font-size: 0.8rem;
            color: var(--grey-dark);
            margin-bottom: 5px;
            margin-left: 10px;
        }

        .message-content {
            padding: 12px 15px;
            border-radius: 18px;
            position: relative;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.1);
        }

        .message.self .message-content {
            background: var(--primary-color);
            color: var(--light-color);
            border-bottom-right-radius: 5px;
        }

        .message.other .message-content {
            background: var(--grey-light);
            color: var(--dark-color);
            border-bottom-left-radius: 5px;
        }

        .message-time {
            font-size: 0.7rem;
            margin-top: 5px;
            opacity: 0.8;
            text-align: right;
        }

        .message-input {
            padding: 15px 20px;
            background: var(--grey-light);
            border-top: 1px solid var(--grey);
            display: flex;
            gap: 10px;
        }

        .message-input input {
            flex: 1;
            padding: 12px 15px;
            border: 1px solid var(--grey);
            border-radius: 24px;
            font-size: 0.95rem;
            transition: var(--transition);
        }

        .message-input input:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 2px rgba(76, 175, 80, 0.2);
        }

        .send-button {
            background: var(--primary-color);
            color: var(--light-color);
            border: none;
            border-radius: 50%;
            width: 50px;
            height: 50px;
            display: flex;
            justify-content: center;
            align-items: center;
            cursor: pointer;
            transition: var(--transition);
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
        }

        .send-button:hover {
            background: #3d8b40;
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
        }

        .send-button:active {
            transform: translateY(0);
        }

        .system-message {
            align-self: center;
            background: var(--grey);
            color: var(--dark-color);
            padding: 8px 15px;
            border-radius: 20px;
            font-size: 0.9rem;
            margin: 10px 0;
            max-width: 70%;
            text-align: center;
        }

        .notification {
            position: fixed;
            top: 20px;
            right: 20px;
            padding: 15px 20px;
            border-radius: var(--border-radius);
            background: var(--light-color);
            box-shadow: var(--shadow);
            display: flex;
            align-items: center;
            gap: 10px;
            transform: translateX(150%);
            transition: transform 0.3s ease;
            z-index: 1000;
        }

        .notification.show {
            transform: translateX(0);
        }

        .notification.success {
            border-left: 4px solid var(--success);
        }

        .notification.error {
            border-left: 4px solid var(--error);
        }

        .notification i {
            font-size: 1.2rem;
        }

        .notification.success i {
            color: var(--success);
        }

        .notification.error i {
            color: var(--error);
        }

        /* Responsive design */
        @media (max-width: 768px) {
            .chat-container {
                height: 95vh;
            }
            
            .chat-main {
                flex-direction: column;
            }
            
            .sidebar {
                width: 100%;
                height: auto;
                border-right: none;
                border-bottom: 1px solid var(--grey);
                padding: 15px;
            }
            
            .messages-container {
                padding: 15px;
            }
            
            .message {
                max-width: 90%;
            }
        }

        /* Scrollbar styling */
        ::-webkit-scrollbar {
            width: 8px;
        }

        ::-webkit-scrollbar-track {
            background: var(--grey-light);
        }

        ::-webkit-scrollbar-thumb {
            background: var(--grey-dark);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: #757575;
        }

        /* Animation for new messages */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .message {
            animation: fadeIn 0.3s ease;
        }
    </style>
</head>
<body>
    <div class="chat-container">
        <div class="chat-header">
            <h2><i class="fas fa-comments"></i> LeftoverShare Chat</h2>
            <div class="user-info">
                <i class="fas fa-user"></i>
                <span><%= chatId %></span>
            </div>
        </div>
        
        <div class="chat-main">
            <div class="sidebar">
                <div class="target-input">
                    <div class="sidebar-title"><i class="fas fa-user-plus"></i> Chat with</div>
                    <input type="text" id="targetId" 
                           value="<%= (targetId != null ? targetId : "") %>" 
                           placeholder="Enter partner ChatId (e.g., NGO_3 or DP_5)" />
                </div>
                
                <div class="online-users">
                    <div class="sidebar-title"><i class="fas fa-users"></i> Recent Contacts</div>
                    <ul class="user-list">
                        <li class="user-item"><i class="fas fa-user-circle"></i> NGO_15</li>
                        <li class="user-item"><i class="fas fa-user-circle"></i> DP_22</li>
                        <li class="user-item"><i class="fas fa-user-circle"></i> NGO_7</li>
                        <li class="user-item active"><i class="fas fa-user-circle"></i> <%= (targetId != null ? targetId : "Select a user") %></li>
                    </ul>
                </div>
            </div>
            
            <div class="chat-content">
                <div id="messages" class="messages-container">
                    <% for (String msgHtml : previousMessages) { %>
                        <%= msgHtml %>
                    <% } %>
                </div>
                
                <div class="message-input">
                    <input type="text" id="msgBox" placeholder="Type your message..." />
                    <button class="send-button" onclick="sendMessage()">
                        <i class="fas fa-paper-plane"></i>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <div class="notification" id="notification">
        <i class="fas fa-info-circle"></i>
        <span id="notification-text"></span>
    </div>

    <script>
    const chatId = "<%= chatId %>";
    const wsUrl = "ws://" + window.location.host + "<%= request.getContextPath() %>/chat";
    const ws = new WebSocket(wsUrl);

    ws.onopen = () => {
        console.log("✅ Connected as " + chatId);
        showNotification("Connected to chat server", "success");
    };

    ws.onmessage = (event) => {
        const messagesContainer = document.getElementById("messages");
        const msg = event.data;
        let formattedMsg = "";

        if (msg.startsWith("FROM:")) {
            const firstColon = msg.indexOf(":");
            const secondColon = msg.indexOf(":", firstColon + 1);
            const fromUser = msg.substring(firstColon + 1, secondColon);
            const text = msg.substring(secondColon + 1);
            const timestamp = new Date().toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});

            formattedMsg = `<div class="message other">
                <div class="message-sender">${fromUser}</div>
                <div class="message-content">
                    <div class="message-text">${text}</div>
                    <div class="message-time">${timestamp}</div>
                </div>
            </div>`;
            
            // Show notification for new message if not focused on chat
            if (!document.hasFocus()) {
                showNotification(`New message from ${fromUser}`, "success");
            }
        } else {
            formattedMsg = `<div class="system-message">${msg}</div>`;
        }

        messagesContainer.insertAdjacentHTML("beforeend", formattedMsg);
        scrollToBottom();
    };

    ws.onclose = () => {
        console.log("❌ Disconnected");
        showNotification("Disconnected from chat server", "error");
    };

    function sendMessage() {
        const targetId = document.getElementById("targetId").value.trim();
        const text = document.getElementById("msgBox").value.trim();

        if (!targetId || !text) {
            showNotification("Please enter a target chat ID and message", "error");
            return;
        }

        ws.send("TO:" + targetId + ":" + text);

        const timestamp = new Date().toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
        const messagesContainer = document.getElementById("messages");
        
        messagesContainer.insertAdjacentHTML("beforeend", 
            `<div class="message self">
                <div class="message-content">
                    <div class="message-text">${text}</div>
                    <div class="message-time">${timestamp}</div>
                </div>
            </div>`
        );
        
        document.getElementById("msgBox").value = "";
        scrollToBottom();
    }

    function scrollToBottom() {
        const messagesContainer = document.getElementById("messages");
        messagesContainer.scrollTop = messagesContainer.scrollHeight;
    }

    function showNotification(message, type) {
        const notification = document.getElementById("notification");
        const notificationText = document.getElementById("notification-text");
        
        notificationText.textContent = message;
        notification.className = "notification " + type;
        notification.classList.add("show");
        
        setTimeout(() => {
            notification.classList.remove("show");
        }, 3000);
    }

    window.onload = () => {
        scrollToBottom();
        document.getElementById("msgBox").focus();
        
        // Allow sending message with Enter key
        document.getElementById("msgBox").addEventListener("keypress", function(e) {
            if (e.key === "Enter") {
                sendMessage();
            }
        });
        
        // Update active user when targetId changes
        document.getElementById("targetId").addEventListener("change", function() {
            const userItems = document.querySelectorAll(".user-item");
            userItems.forEach(item => {
                item.classList.remove("active");
                if (item.textContent.includes(this.value)) {
                    item.classList.add("active");
                }
            });
        });
        
        // Click handler for user list items
        document.querySelectorAll(".user-item").forEach(item => {
            item.addEventListener("click", function() {
                if (!this.classList.contains("active")) {
                    document.querySelectorAll(".user-item").forEach(i => i.classList.remove("active"));
                    this.classList.add("active");
                    const username = this.textContent.trim();
                    if (username !== "Select a user") {
                        document.getElementById("targetId").value = username;
                    }
                }
            });
        });
    };
    </script>
</body>
</html>