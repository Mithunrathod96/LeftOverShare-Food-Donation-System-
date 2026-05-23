-- LeftOverShare Database Schema (Persistent Version)
-- "IF NOT EXISTS" ensures tables are only created if they don't already exist.
-- To preserve data, we NO LONGER use "DROP TABLE" on startup.

-- Users Table (With Profiles and Gamification)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(255),
    donation_streak INT DEFAULT 0,
    last_donation_date DATE,
    total_donations INT DEFAULT 0,
    meals_saved INT DEFAULT 0,
    co2_saved_total DOUBLE DEFAULT 0.0
);

-- Delivery Partners Table
CREATE TABLE IF NOT EXISTS delivery_partners (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),
    vehicle_number VARCHAR(50),
    status VARCHAR(20) DEFAULT 'Active',
    coins_balance INT DEFAULT 0
);

-- Donations Table (Complete with OTP, Delivery Partner, and Pickup stats)
CREATE TABLE IF NOT EXISTS donations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donor_username VARCHAR(50),
    food_name VARCHAR(100),
    quantity VARCHAR(50),
    location VARCHAR(255),
    expiry_time TIMESTAMP NULL,
    status VARCHAR(20) DEFAULT 'Available',
    accepted_by VARCHAR(50),
    category VARCHAR(50),
    co2_saved DOUBLE DEFAULT 0.0,
    review_submitted BOOLEAN DEFAULT FALSE,
    otp_code VARCHAR(10),
    otp_verified BOOLEAN DEFAULT FALSE,
    delivery_status VARCHAR(20) DEFAULT 'Pending',
    delivery_partner_id INT,
    pickup_time TIMESTAMP NULL,
    FOREIGN KEY (donor_username) REFERENCES users(username),
    FOREIGN KEY (delivery_partner_id) REFERENCES delivery_partners(id)
);

-- Dream Drops Table
CREATE TABLE IF NOT EXISTS dream_drops (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    food_item VARCHAR(100),
    quantity INT,
    scheduled_date DATE,
    location VARCHAR(255),
    status VARCHAR(20) DEFAULT 'SCHEDULED',
    claimed_by INT,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Notifications Table
CREATE TABLE IF NOT EXISTS notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    title VARCHAR(255),
    message TEXT,
    link VARCHAR(255),
    status VARCHAR(20) DEFAULT 'UNREAD',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Reviews Table
CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donation_id INT,
    reviewer_id INT,
    reviewee_id INT,
    rating INT,
    comment TEXT,
    tags VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (donation_id) REFERENCES donations(id)
);

-- Chat Messages Table
CREATE TABLE IF NOT EXISTS chat_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sender VARCHAR(50),
    receiver VARCHAR(50),
    message TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN DEFAULT FALSE
);

-- User Badges Table
CREATE TABLE IF NOT EXISTS user_badges (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    badge_name VARCHAR(255),
    awarded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
