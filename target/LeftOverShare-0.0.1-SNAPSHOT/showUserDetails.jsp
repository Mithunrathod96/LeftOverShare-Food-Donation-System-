<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.net.URLEncoder" %>
<html>
<head>
    <title>Donor Details | LeftoverShare</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #4CAF50;
            --primary-dark: #388E3C;
            --primary-light: #E8F5E9;
            --primary-gradient: linear-gradient(135deg, #4CAF50 0%, #388E3C 100%);
            --secondary: #FF9800;
            --accent: #2196F3;
            --accent-gradient: linear-gradient(135deg, #2196F3 0%, #1976D2 100%);
            --light: #f8f9fa;
            --dark: #343a40;
            --gray: #6c757d;
            --light-gray: #e9ecef;
            --success: #28a745;
            --danger: #dc3545;
            --warning: #ffc107;
            --info: #17a2b8;
            --border-radius: 10px;
            --border-radius-sm: 5px;
            --box-shadow: 0 3px 10px rgba(0, 0, 0, 0.08);
            --box-shadow-hover: 0 5px 15px rgba(0, 0, 0, 0.12);
            --transition: all 0.2s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e8f5e9 100%);
            color: #333;
            line-height: 1.4;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 10px;
            font-size: 14px;
        }

        .container {
            max-width: 600px;
            width: 100%;
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            overflow: hidden;
        }

        .header {
            background: var(--primary-gradient);
            color: white;
            padding: 1rem 1.2rem;
            text-align: center;
            position: relative;
        }

        .header h1 {
            font-size: 1.3rem;
            font-weight: 600;
            margin-bottom: 0.2rem;
        }

        .header p {
            opacity: 0.9;
            font-size: 0.8rem;
        }

        .header-icon {
            position: absolute;
            top: -8px;
            right: 12px;
            font-size: 2.8rem;
            opacity: 0.1;
        }

        .content {
            padding: 1.2rem;
        }

        .info-card {
            background: var(--light);
            border-radius: var(--border-radius);
            padding: 1rem;
            margin-bottom: 1rem;
            box-shadow: var(--box-shadow);
        }

        .info-card h2 {
            font-size: 1.1rem;
            color: var(--primary-dark);
            margin-bottom: 0.8rem;
            padding-bottom: 0.4rem;
            border-bottom: 1px solid var(--primary-light);
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .info-card h2 i {
            font-size: 1.1rem;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 0.8rem;
        }

        .info-item {
            display: flex;
            flex-direction: column;
            gap: 0.2rem;
        }

        .info-label {
            font-size: 0.75rem;
            color: var(--gray);
            font-weight: 500;
        }

        .info-value {
            font-size: 0.85rem;
            font-weight: 500;
            color: var(--dark);
            word-break: break-word;
        }

        .action-section {
            margin-top: 1.2rem;
        }

        .action-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 1rem;
        }

        .action-card {
            background: white;
            border-radius: var(--border-radius);
            padding: 1rem;
            box-shadow: var(--box-shadow);
            border: 1px solid var(--light-gray);
            text-align: center;
            transition: var(--transition);
        }

        .action-card:hover {
            transform: translateY(-2px);
            box-shadow: var(--box-shadow-hover);
        }

        .action-icon {
            font-size: 1.6rem;
            margin-bottom: 0.6rem;
            color: var(--primary);
            background: var(--primary-light);
            width: 45px;
            height: 45px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            margin: 0 auto 0.6rem;
        }

        .action-card h3 {
            font-size: 1rem;
            margin-bottom: 0.4rem;
            color: var(--dark);
        }

        .action-card p {
            color: var(--gray);
            margin-bottom: 0.8rem;
            font-size: 0.8rem;
            line-height: 1.3;
        }

        .btn {
            display: inline-block;
            padding: 0.5rem 1rem;
            border-radius: 50px;
            font-weight: 500;
            text-decoration: none;
            transition: var(--transition);
            border: none;
            cursor: pointer;
            font-family: 'Poppins', sans-serif;
            font-size: 0.8rem;
            text-align: center;
        }

        .btn-primary {
            background: var(--primary-gradient);
            color: white;
            box-shadow: 0 2px 8px rgba(76, 175, 80, 0.25);
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #388E3C 0%, #2E7D32 100%);
            color: white;
            transform: translateY(-1px);
            box-shadow: 0 3px 10px rgba(76, 175, 80, 0.35);
        }

        .btn-accent {
            background: var(--accent-gradient);
            color: white;
            box-shadow: 0 2px 8px rgba(33, 150, 243, 0.25);
        }

        .btn-accent:hover {
            background: linear-gradient(135deg, #1976D2 0%, #0D47A1 100%);
            color: white;
            transform: translateY(-1px);
            box-shadow: 0 3px 10px rgba(33, 150, 243, 0.35);
        }

        .btn-danger {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            color: white;
            box-shadow: 0 2px 8px rgba(220, 53, 69, 0.25);
        }

        .btn-danger:hover {
            background: linear-gradient(135deg, #c82333 0%, #a71e2a 100%);
            color: white;
            transform: translateY(-1px);
            box-shadow: 0 3px 10px rgba(220, 53, 69, 0.35);
        }

        .call-section {
            background: var(--light);
            border-radius: var(--border-radius);
            padding: 1rem;
            margin-top: 1rem;
            box-shadow: var(--box-shadow);
            text-align: center;
        }

        .call-section h2 {
            font-size: 1.1rem;
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
        }

        .call-section h2 i {
            font-size: 1.1rem;
        }

        .call-section p {
            font-size: 0.8rem;
            color: var(--gray);
            margin-bottom: 0.8rem;
        }

        .call-status {
            margin: 0.6rem 0;
            padding: 0.5rem 0.8rem;
            border-radius: 50px;
            background: white;
            display: inline-block;
            font-weight: 500;
            font-size: 0.8rem;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.08);
        }

        .call-status.danger {
            background: #f8d7da;
            color: #721c24;
        }

        .call-controls {
            display: flex;
            justify-content: center;
            gap: 0.6rem;
            margin-top: 0.8rem;
            flex-wrap: wrap;
        }

        .btn-call {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.9rem;
        }

        .footer {
            text-align: center;
            color: var(--gray);
            margin-top: 1.2rem;
            padding-top: 0.8rem;
            border-top: 1px solid var(--light-gray);
            font-size: 0.75rem;
        }

        /* Animation for elements */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .container {
            animation: fadeIn 0.4s ease-out;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .content {
                padding: 1rem;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .action-grid {
                grid-template-columns: 1fr;
            }
            
            .call-controls {
                flex-direction: column;
                align-items: center;
            }
            
            .btn-call {
                width: 45px;
                height: 45px;
            }
        }

        @media (max-width: 576px) {
            body {
                padding: 8px;
            }
            
            .header {
                padding: 0.8rem 1rem;
            }
            
            .header h1 {
                font-size: 1.1rem;
            }
            
            .header p {
                font-size: 0.75rem;
            }
            
            .content {
                padding: 0.8rem;
            }
            
            .info-card, .action-card, .call-section {
                padding: 0.8rem;
            }
            
            .btn {
                padding: 0.5rem 0.8rem;
                width: 100%;
                font-size: 0.75rem;
            }
            
            .action-icon {
                width: 40px;
                height: 40px;
                font-size: 1.4rem;
            }
            
            .info-card h2 {
                font-size: 1rem;
            }
            
            .call-section h2 {
                font-size: 1rem;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <i class="fas fa-hand-holding-heart header-icon"></i>
            <h1>Donor Details</h1>
            <p>Contact information for your donation</p>
        </div>

        <div class="content">
            <!-- Donor Information Card -->
            <div class="info-card">
                <h2><i class="fas fa-user-circle"></i> Donor Information</h2>
                <div class="info-grid">
                    <div class="info-item">
                        <span class="info-label">Name</span>
                        <span class="info-value"><%= request.getAttribute("donorName") %></span>
                    </div>
                    
                    <div class="info-item">
                        <span class="info-label">Phone</span>
                        <span class="info-value"><%= request.getAttribute("donorPhone") %></span>
                    </div>
                    
                    <div class="info-item">
                        <span class="info-label">Email</span>
                        <span class="info-value"><%= request.getAttribute("donorEmail") %></span>
                    </div>
                    
                    <div class="info-item">
                        <span class="info-label">Location</span>
                        <span class="info-value"><%= request.getAttribute("location") %></span>
                    </div>
                    
                    <div class="info-item">
                        <span class="info-label">Address</span>
                        <span class="info-value"><%= request.getAttribute("donorAddress") %></span>
                    </div>
                </div>
            </div>

            <!-- Action Section -->
            <div class="action-section">
                <div class="action-grid">
                    <!-- Map Directions -->
                    
                    <div class="action-card">
                        <div class="action-icon">
                            <i class="fas fa-map-marked-alt"></i>
                        </div>
                        <h3>Get Directions</h3>
                        <p>View donor location on Google Maps</p>
                        <%
                            String location = (String) request.getAttribute("location");
                            if (location != null && !location.trim().isEmpty()) {
                                String encodedLocation = URLEncoder.encode(location, "UTF-8");
                        %>
                            <a href="https://www.google.com/maps/dir/?api=1&destination=<%= encodedLocation %>" 
                               target="_blank" class="btn btn-primary">
                                <i class="fas fa-map-marker-alt"></i> View Map
                            </a>
                        <%
                            }
                        %>
                    </div>

                    <!-- Verify OTP -->
                    <div class="action-card">
                        <div class="action-icon">
                            <i class="fas fa-shield-check"></i>
                        </div>
                        <h3>Verify OTP</h3>
                        <p>Complete donation with one-time password</p>
                        <form action="verifyOtp.jsp" method="get" style="margin: 0;">
                            <input type="hidden" name="donationId" value="<%= request.getAttribute("donationId") %>">
                            <button type="submit" class="btn btn-accent">
                                <i class="fas fa-check-circle"></i> Verify OTP
                            </button>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Call Section -->
            <%
                String donorUsername = (String) request.getAttribute("donorUsername");
                String deliveryUsername = (String) session.getAttribute("deliveryUsername");
            %>

            <% if (donorUsername != null && deliveryUsername != null) { %>
                <div class="call-section">
                    <h2><i class="fas fa-phone-alt"></i> Voice Call</h2>
                    <p>Call donor directly using WebRTC</p>
                    
                    <div class="call-status" id="callStatus">Ready to call</div>
                    
                    <div class="call-controls">
                        <button id="webrtcCallBtn" class="btn btn-primary btn-call">
                            <i class="fas fa-phone"></i>
                        </button>
                        
                        <button id="hangupBtn" class="btn btn-danger btn-call" disabled>
                            <i class="fas fa-phone-slash"></i>
                        </button>
                    </div>
                    
                    <audio id="remoteAudio" autoplay></audio>
                </div>
            <% } else { %>
                <div class="call-section">
                    <div class="call-status danger">Unable to initiate call — missing user information.</div>
                </div>
            <% } %>

            <!-- Footer -->
            <div class="footer">
                <p>LeftoverShare © 2025 — Connecting donors with those in need</p>
            </div>
        </div>
    </div>

    <!-- WebRTC Script (only runs if both usernames are present) -->
    <% if (donorUsername != null && deliveryUsername != null) { %>
    <script>
        const me = "<%= deliveryUsername %>";
        const peerUserId = "<%= donorUsername %>";
        const wsUrl = (location.protocol === "https:" ? "wss://" : "ws://") + location.host + "<%= request.getContextPath() %>/call";

        let socket, pc, localStream;
        const callBtn = document.getElementById("webrtcCallBtn");
        const hangupBtn = document.getElementById("hangupBtn");
        const statusEl = document.getElementById("callStatus");
        const remoteAudio = document.getElementById("remoteAudio");

        function setStatus(msg, isError = false) {
            statusEl.textContent = msg;
            if (isError) {
                statusEl.classList.add("danger");
            } else {
                statusEl.classList.remove("danger");
            }
        }

        function ensureSocket() {
            return new Promise((resolve) => {
                if (socket && socket.readyState === WebSocket.OPEN) return resolve();
                
                socket = new WebSocket(wsUrl);
                
                socket.onopen = () => {
                    socket.send(JSON.stringify({ 
                        type: "register", 
                        userId: me, 
                        role: "deliveryPartner" 
                    }));
                    resolve();
                };
                
                socket.onmessage = async (event) => {
                    const data = JSON.parse(event.data);
                    
                    if (data.type === "answer") {
                        await pc.setRemoteDescription(new RTCSessionDescription(data.answer));
                        setStatus("Connected");
                    } 
                    else if (data.type === "candidate") {
                        try { 
                            await pc.addIceCandidate(new RTCIceCandidate(data.candidate)); 
                        } catch(e) {
                            console.error("Error adding ice candidate:", e);
                        }
                    } 
                    else if (data.type === "hangup") {
                        endCallUI("Donor ended the call");
                    }
                    else if (data.type === "error") {
                        setStatus("Error: " + data.message, true);
                    }
                };
                
                socket.onerror = (error) => {
                    console.error("WebSocket error:", error);
                    setStatus("Connection error", true);
                };
                
                socket.onclose = () => {
                    setStatus("Disconnected", true);
                };
            });
        }

        async function startCall() {
            try {
                setStatus("Initializing call...");
                await ensureSocket();
                
                setStatus("Requesting microphone access...");
                localStream = await navigator.mediaDevices.getUserMedia({ 
                    audio: true,
                    video: false
                });

                setStatus("Setting up connection...");
                pc = new RTCPeerConnection({ 
                    iceServers: [{ 
                        urls: "stun:stun.l.google.com:19302" 
                    }] 
                });

                // Add local stream to connection
                localStream.getTracks().forEach(track => {
                    pc.addTrack(track, localStream);
                });

                // Handle ICE candidates
                pc.onicecandidate = (event) => {
                    if (event.candidate) {
                        socket.send(JSON.stringify({ 
                            type: "candidate", 
                            candidate: event.candidate, 
                            to: peerUserId 
                        }));
                    }
                };

                // Handle remote stream
                pc.ontrack = (event) => {
                    remoteAudio.srcObject = event.streams[0];
                };

                // Create and send offer
                setStatus("Calling donor...");
                const offer = await pc.createOffer();
                await pc.setLocalDescription(offer);
                
                socket.send(JSON.stringify({ 
                    type: "offer", 
                    offer: offer, 
                    to: peerUserId 
                }));

                // Update UI
                callBtn.disabled = true;
                hangupBtn.disabled = false;
                
            } catch (err) {
                console.error("Call error:", err);
                setStatus("Call failed: " + err.message, true);
                cleanup();
            }
        }

        function hangup() {
            try { 
                socket.send(JSON.stringify({ 
                    type: "hangup", 
                    to: peerUserId 
                })); 
            } catch (e) {
                console.error("Error sending hangup:", e);
            }
            endCallUI("Call ended");
        }

        function endCallUI(reason) {
            setStatus(reason || "Call ended");
            cleanup();
            callBtn.disabled = false;
            hangupBtn.disabled = true;
        }

        function cleanup() {
            // Stop local stream
            if (localStream) {
                localStream.getTracks().forEach(track => track.stop());
                localStream = null;
            }
            
            // Close peer connection
            if (pc) {
                try { 
                    pc.close(); 
                } catch (e) {
                    console.error("Error closing peer connection:", e);
                }
                pc = null;
            }
        }

        // Event listeners
        callBtn.addEventListener("click", startCall);
        hangupBtn.addEventListener("click", hangup);

        // Cleanup on page unload
        window.addEventListener('beforeunload', () => {
            if (pc) {
                hangup();
            }
        });
    </script>
    <% } %>
</body>
</html>