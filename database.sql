-- LeftOverShare Database Schema
CREATE DATABASE IF NOT EXISTS leftover_share;
USE leftover_share;

-- Users Table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL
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

-- Donations Table
CREATE TABLE IF NOT EXISTS donations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donor_username VARCHAR(50),
    food_name VARCHAR(100),
    quantity VARCHAR(50),
    location VARCHAR(255),
    expiry_time TIMESTAMP,
    status VARCHAR(20) DEFAULT 'SCHEDULED',
    accepted_by VARCHAR(50),
    category VARCHAR(50),
    review_submitted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (donor_username) REFERENCES users(username)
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
    read_at TIMESTAMP,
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
