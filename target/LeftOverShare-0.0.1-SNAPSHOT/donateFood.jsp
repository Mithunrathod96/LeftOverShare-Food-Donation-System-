<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Donate Food | LeftoverShare</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background: linear-gradient(to right, #e8f5e9, #ffffff);
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }

        .form-container {
            background-color: #ffffff;
            padding: 2.5rem 3rem;
            border-radius: 16px;
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.1);
            max-width: 500px;
            width: 100%;
        }

        h2 {
            color: #2E7D32;
            text-align: center;
            margin-bottom: 2rem;
        }

        label {
            font-weight: 500;
            display: block;
            margin-top: 1rem;
            color: #444;
        }

        input[type="text"],
        select {
            width: 100%;
            padding: 0.8rem;
            margin-top: 0.3rem;
            border: 1px solid #ccc;
            border-radius: 8px;
            box-sizing: border-box;
            font-size: 1rem;
        }

        input[type="submit"] {
            margin-top: 2rem;
            background-color: #4CAF50;
            color: white;
            padding: 0.9rem;
            border: none;
            width: 100%;
            font-size: 1rem;
            border-radius: 8px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }

        input[type="submit"]:hover {
            background-color: #388e3c;
        }

        .back {
            display: block;
            margin-top: 1.5rem;
            text-align: center;
            text-decoration: none;
            color: #888;
            font-size: 0.95rem;
        }

        .back:hover {
            text-decoration: underline;
        }

        #locStatus {
            font-size: 0.9rem;
            color: #666;
            margin-top: 5px;
        }
    </style>
</head>
<body>
    <div class="form-container">
        <h2><i class="fas fa-utensils"></i> Donate Leftover Food</h2>
        <form action="DonateFoodServlet" method="post">
            <label for="foodName">🍛 Food Name:</label>
            <input type="text" name="foodName" id="foodName" required>

            <label for="quantity">📦 Quantity (kg):</label>
            <input type="text" name="quantity" id="quantity" required>

            <!-- ✅ Auto-filled Location -->
            <label for="location">📍 Pickup Location:</label>
            <input type="text" name="location" id="location" placeholder="Fetching your location..." required readonly>
            <div id="locStatus">Detecting location...</div>

            <!-- ✅ New Category Dropdown -->
            <label for="category">📂 Category:</label>
            <select name="category" id="category" required>
                <option value="">-- Select Category --</option>
                <option value="FRUITS">🍎 Fruits</option>
                <option value="MEALS">🍲 Meals</option>
                <option value="CRAVINGS">🍫 Cravings</option>
                <option value="OTHERS">🥗 Others</option>
            </select>

            <!-- ✅ Hidden CO₂ Saved Field -->
            <input type="hidden" name="co2Saved" id="co2Saved">

            <input type="submit" value="Submit Donation">
        </form>

        <a href="userDashboard.jsp" class="back">← Back to Dashboard</a>
    </div>

    <!-- 🎧 Hidden Audio Thank You Player -->
    <div id="thankYouAudio" style="display: none;">
        <audio id="voiceNote" autoplay>
            <source id="audioSource" src="" type="audio/mp3">
            Your browser does not support the audio element.
        </audio>
    </div>

    <script>
        const voiceMessages = [
            "Audio1.mp3",
            "audio2.mp3",
            "Audio3.mp3"
        ];

        function playThankYouNote() {
            const randomIndex = Math.floor(Math.random() * voiceMessages.length);
            const audioSource = document.getElementById("audioSource");
            audioSource.src = voiceMessages[randomIndex];
            document.getElementById("voiceNote").load();
            document.getElementById("thankYouAudio").style.display = "block";
        }

        window.onload = function () {
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.get("donation") === "success") {
                playThankYouNote();
                alert("Please wait until your donation is accepted! ❤️ Thank you for your kindness.");
            }

            // ✅ Auto-fetch human-readable location
            const locInput = document.getElementById("location");
            const locStatus = document.getElementById("locStatus");

            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(success, error);
            } else {
                locStatus.textContent = "Geolocation is not supported by your browser.";
            }

            function success(position) {
                const lat = position.coords.latitude;
                const lon = position.coords.longitude;

                fetch(`https://nominatim.openstreetmap.org/reverse?format=json&lat=${lat}&lon=${lon}`)
                    .then(response => response.json())
                    .then(data => {
                        if (data && data.display_name) {
                            locInput.value = data.display_name; // ✅ Full address
                            locStatus.textContent = "📍 Location detected.";
                        } else {
                            locInput.value = lat + ", " + lon;
                            locStatus.textContent = "⚠️ Address not found, using coordinates.";
                        }
                    })
                    .catch(() => {
                        locInput.value = lat + ", " + lon;
                        locStatus.textContent = "⚠️ Unable to fetch address, using coordinates.";
                    });
            }

            function error() {
                locStatus.textContent = "⚠️ Location access denied. Please enter manually.";
                locInput.removeAttribute("readonly");
                locInput.placeholder = "Enter your pickup location";
            }
        };

        // ✅ Calculate CO₂ saved when user fills quantity
        const quantityInput = document.getElementById("quantity");
        const co2SavedInput = document.getElementById("co2Saved");

        quantityInput.addEventListener("input", function () {
            const qty = parseFloat(quantityInput.value);
            if (!isNaN(qty) && qty > 0) {
                const co2Saved = qty * 2.5; // assume 1 kg food saves 2.5 kg CO₂
                co2SavedInput.value = co2Saved.toFixed(2);
            } else {
                co2SavedInput.value = "";
            }
        });
    </script>
</body>
</html>
