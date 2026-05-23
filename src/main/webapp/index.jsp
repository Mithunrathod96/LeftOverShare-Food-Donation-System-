<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.leftovershare.utill.DBUtil" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareBites - Share Food, Save Lives</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&family=Montserrat:wght@700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2E7D32;
            --primary-light: #4CAF50;
            --primary-dark: #1B5E20;
            --secondary: #FF9800;
            --accent: #F44336;
            --text-dark: #333;
            --text-light: #777;
            --background: #f8fdf8;
            --white: #ffffff;
            --gray-light: #f4f4f4;
            --shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            --transition: all 0.3s ease;
            --gradient-primary: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            --gradient-secondary: linear-gradient(135deg, var(--secondary) 0%, #FFB74D 100%);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html, body {
            width: 100%;
            overflow-x: hidden;
            font-family: 'Poppins', sans-serif;
            background: var(--background);
            color: var(--text-dark);
            scroll-behavior: smooth;
            line-height: 1.6;
        }

        a {
            text-decoration: none;
            color: inherit;
        }

        ul {
            list-style: none;
        }

        .container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Header Styles */
        header {
            background: var(--white);
            box-shadow: var(--shadow);
            position: sticky;
            top: 0;
            z-index: 1000;
            padding: 1rem 0;
            transition: var(--transition);
        }

        header.scrolled {
            padding: 0.5rem 0;
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.1);
        }

        .header-container {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .logo-icon {
            font-size: 2rem;
            color: var(--primary);
            transition: var(--transition);
        }

        .logo-text {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 1.8rem;
            color: var(--primary);
            transition: var(--transition);
        }

        .logo-text span {
            color: var(--secondary);
        }

        .nav-menu {
            display: flex;
            gap: 2rem;
        }

        .nav-link {
            font-weight: 500;
            color: var(--text-dark);
            transition: var(--transition);
            position: relative;
            padding: 0.5rem 0;
        }

        .nav-link:hover {
            color: var(--primary);
        }

        .nav-link::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--primary);
            transition: var(--transition);
        }

        .nav-link:hover::after {
            width: 100%;
        }

        .nav-link.active {
            color: var(--primary);
            font-weight: 600;
        }

        .nav-link.active::after {
            width: 100%;
        }

        .mobile-menu-btn {
            display: none;
            font-size: 1.5rem;
            cursor: pointer;
            color: var(--primary);
            z-index: 1001;
        }

        /* Hero Section with Background Slider */
        .hero {
            padding: 8rem 0;
            position: relative;
            overflow: hidden;
            color: var(--white);
            min-height: 100vh;
            display: flex;
            align-items: center;
        }

        .hero-bg-slider {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            z-index: 0;
        }

        .hero-bg-slide {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-size: cover;
            background-position: center;
            opacity: 0;
            transition: opacity 1.5s ease-in-out, transform 10s linear;
            transform: scale(1.1);
        }

        .hero-bg-slide.active {
            opacity: 1;
            transform: scale(1.02);
        }

        .hero-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(10, 50, 15, 0.75) 0%, rgba(20, 60, 25, 0.5) 100%);
            z-index: 1;
        }

        .hero-content {
            position: relative;
            z-index: 2;
            display: flex;
            align-items: center;
            gap: 3rem;
        }

        .hero-text {
            flex: 1;
            z-index: 1;
        }

        .hero-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 3.8rem;
            line-height: 1.2;
            color: var(--white);
            margin-bottom: 1.5rem;
            text-shadow: 0 2px 10px rgba(0,0,0,0.3);
        }

        .hero-title span {
            color: var(--secondary);
            display: block;
        }

        .hero-subtitle {
            font-size: 1.3rem;
            color: rgba(255, 255, 255, 0.9);
            margin-bottom: 2.5rem;
            line-height: 1.6;
            max-width: 90%;
            text-shadow: 0 1px 5px rgba(0,0,0,0.2);
        }

        .hero-cta {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
            flex-wrap: wrap;
        }

        .btn {
            padding: 0.9rem 2rem;
            border-radius: 50px;
            font-weight: 500;
            font-size: 1rem;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            outline: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            position: relative;
            overflow: hidden;
        }

        .btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
            transition: 0.5s;
        }

        .btn:hover::before {
            left: 100%;
        }

        .btn-primary {
            background: var(--gradient-primary);
            color: var(--white);
            box-shadow: 0 4px 15px rgba(46, 125, 50, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(46, 125, 50, 0.4);
        }

        .btn-secondary {
            background: transparent;
            color: var(--primary);
            border: 2px solid var(--primary);
        }

        .btn-secondary:hover {
            background: rgba(46, 125, 50, 0.1);
            transform: translateY(-3px);
        }

        .btn-accent {
            background: var(--gradient-secondary);
            color: var(--white);
            box-shadow: 0 4px 15px rgba(255, 152, 0, 0.3);
        }

        .btn-accent:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(255, 152, 0, 0.4);
        }

        .hero-image {
            flex: 1;
            position: relative;
            z-index: 2;
        }

        .slider-container {
            width: 100%;
            height: 400px;
            position: relative;
            perspective: 1000px;
            transform-style: preserve-3d;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: auto;
        }

        .slide {
            position: absolute;
            width: 100%;
            height: 100%;
            border-radius: 20px;
            box-shadow: var(--shadow);
            transition: all 0.6s cubic-bezier(0.4, 0, 0.2, 1);
            opacity: 0;
            object-fit: cover;
        }

        .slide[data-status="active"] {
            opacity: 1;
            transform: translateX(0) translateZ(0) scale(1);
            z-index: 3;
            filter: brightness(1.05) contrast(1.1);
            box-shadow: 0 15px 35px rgba(0,0,0,0.2);
        }

        .slide[data-status="next"] {
            opacity: 0.6;
            transform: translateX(12%) translateZ(-50px) scale(0.9);
            z-index: 2;
        }

        .slide[data-status="prev"] {
            opacity: 0.6;
            transform: translateX(-12%) translateZ(-50px) scale(0.9);
            z-index: 2;
        }
        
        .slide[data-status="hidden"] {
            opacity: 0;
            transform: translateX(0) translateZ(-100px) scale(0.8);
            z-index: 1;
            pointer-events: none;
        }

        .floating-elements {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
        }

        .floating-element {
            position: absolute;
            background: var(--white);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);
            animation: float 6s ease-in-out infinite;
        }

        .floating-element:nth-child(1) {
            width: 60px;
            height: 60px;
            top: 10%;
            left: 5%;
            animation-delay: 0s;
        }

        .floating-element:nth-child(2) {
            width: 40px;
            height: 40px;
            top: 70%;
            left: 10%;
            animation-delay: 2s;
        }

        .floating-element:nth-child(3) {
            width: 50px;
            height: 50px;
            top: 40%;
            right: 5%;
            animation-delay: 4s;
        }

        .floating-element i {
            color: var(--primary);
            font-size: 1.5rem;
        }

        @keyframes float {
            0% { transform: translateY(0) rotate(0deg); }
            50% { transform: translateY(-20px) rotate(10deg); }
            100% { transform: translateY(0) rotate(0deg); }
        }

        .stats-container {
            display: flex;
            justify-content: space-around;
            margin-top: 4rem;
            text-align: center;
            flex-wrap: wrap;
            gap: 2rem;
            position: relative;
            z-index: 1;
        }

        .stat-item {
            padding: 1.5rem;
            background: var(--white);
            border-radius: 15px;
            box-shadow: var(--shadow);
            min-width: 180px;
            transition: var(--transition);
        }

        .stat-item:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.15);
        }

        .stat-number {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2.5rem;
            color: var(--primary);
            margin-bottom: 0.5rem;
            background: var(--gradient-primary);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .stat-text {
            color: var(--text-light);
            font-weight: 500;
        }

        /* How It Works Section */
        .section {
            padding: 5rem 0;
        }

        .section-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2.5rem;
            text-align: center;
            color: var(--primary-dark);
            margin-bottom: 3rem;
            position: relative;
        }

        .section-title::after {
            content: '';
            position: absolute;
            bottom: -15px;
            left: 50%;
            transform: translateX(-50%);
            width: 80px;
            height: 4px;
            background: var(--secondary);
            border-radius: 2px;
        }

        .section-subtitle {
            text-align: center;
            color: var(--text-light);
            max-width: 700px;
            margin: 0 auto 3rem;
            font-size: 1.1rem;
        }

        .steps-container {
            display: flex;
            justify-content: space-between;
            gap: 2rem;
            margin-top: 3rem;
            flex-wrap: wrap;
        }

        .step-card {
            flex: 1;
            min-width: 250px;
            background: var(--white);
            border-radius: 15px;
            padding: 2.5rem 2rem;
            box-shadow: var(--shadow);
            text-align: center;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .step-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 5px;
            background: var(--gradient-primary);
        }

        .step-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.1);
        }

        .step-number {
            position: absolute;
            top: 15px;
            right: 15px;
            width: 30px;
            height: 30px;
            background: var(--primary-light);
            color: var(--white);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            font-size: 0.9rem;
        }

        .step-icon {
            width: 80px;
            height: 80px;
            background: rgba(46, 125, 50, 0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1.5rem;
            font-size: 2rem;
            color: var(--primary);
            transition: var(--transition);
        }

        .step-card:hover .step-icon {
            background: var(--gradient-primary);
            color: var(--white);
            transform: scale(1.1);
        }

        .step-title {
            font-size: 1.3rem;
            font-weight: 600;
            margin-bottom: 1rem;
            color: var(--primary-dark);
        }

        .step-description {
            color: var(--text-light);
            line-height: 1.6;
        }

        /* Impact Section */
        .impact {
            background: linear-gradient(to right, var(--primary-dark), var(--primary));
            color: var(--white);
            padding: 5rem 0;
            position: relative;
            overflow: hidden;
        }

        .impact::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 320"><path fill="%23ffffff" fill-opacity="0.05" d="M0,96L48,112C96,128,192,160,288,160C384,160,480,128,576,112C672,96,768,96,864,112C960,128,1056,160,1152,160C1248,160,1344,128,1392,112L1440,96L1440,320L1392,320C1344,320,1248,320,1152,320C1056,320,960,320,864,320C768,320,672,320,576,320C480,320,384,320,288,320C192,320,96,320,48,320L0,320Z"></path></svg>');
            background-size: cover;
            background-position: bottom;
        }

        .impact .section-title {
            color: var(--white);
        }

        .impact .section-title::after {
            background: var(--secondary);
        }

        .impact-content {
            display: flex;
            align-items: center;
            gap: 3rem;
            position: relative;
            z-index: 1;
        }

        .impact-text {
            flex: 1;
        }

        .impact-stats {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 2rem;
            margin-top: 2rem;
        }

        .impact-stat {
            text-align: center;
            padding: 1.5rem;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 15px;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            transition: var(--transition);
        }

        .impact-stat:hover {
            transform: translateY(-5px);
            background: rgba(255, 255, 255, 0.15);
        }

        .impact-number {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2.2rem;
            margin-bottom: 0.5rem;
            color: var(--secondary);
        }

        .impact-image {
            flex: 1;
            position: relative;
        }

        .impact-img {
            width: 100%;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
            transition: var(--transition);
        }

        .impact-image:hover .impact-img {
            transform: scale(1.02);
        }

        /* Testimonials */
        .testimonials-container {
            display: flex;
            gap: 2rem;
            margin-top: 3rem;
            flex-wrap: wrap;
        }

        .testimonial-card {
            flex: 1;
            min-width: 300px;
            background: var(--white);
            border-radius: 15px;
            padding: 2.5rem 2rem;
            box-shadow: var(--shadow);
            position: relative;
            transition: var(--transition);
        }

        .testimonial-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }

        .testimonial-text {
            color: var(--text-light);
            font-style: italic;
            line-height: 1.6;
            margin-bottom: 1.5rem;
            position: relative;
            z-index: 1;
        }

        .testimonial-author {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .author-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            object-fit: cover;
            border: 3px solid var(--primary-light);
        }

        .author-details {
            display: flex;
            flex-direction: column;
        }

        .author-name {
            font-weight: 600;
            color: var(--primary-dark);
        }

        .author-role {
            font-size: 0.9rem;
            color: var(--text-light);
        }

        .quote-icon {
            position: absolute;
            top: 20px;
            right: 20px;
            font-size: 3rem;
            color: rgba(46, 125, 50, 0.1);
            z-index: 0;
        }

        /* Login Section */
        .login-section {
            background: var(--gray-light);
            padding: 5rem 0;
            text-align: center;
            position: relative;
        }

        .login-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 320"><path fill="%23ffffff" fill-opacity="0.5" d="M0,160L48,170.7C96,181,192,203,288,197.3C384,192,480,160,576,160C672,160,768,192,864,192C960,192,1056,160,1152,144C1248,128,1344,128,1392,128L1440,128L1440,320L1392,320C1344,320,1248,320,1152,320C1056,320,960,320,864,320C768,320,672,320,576,320C480,320,384,320,288,320C192,320,96,320,48,320L0,320Z"></path></svg>');
            background-size: cover;
            background-position: bottom;
        }

        .login-box {
            max-width: 500px;
            margin: 0 auto;
            background: var(--white);
            padding: 3rem;
            border-radius: 20px;
            box-shadow: var(--shadow);
            position: relative;
            z-index: 1;
            transition: var(--transition);
        }

        .login-box:hover {
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.15);
        }

        .login-title {
            font-size: 1.8rem;
            font-weight: 600;
            margin-bottom: 1.5rem;
            color: var(--primary-dark);
        }

        .login-description {
            color: var(--text-light);
            margin-bottom: 2rem;
            line-height: 1.6;
        }

        .role-selector {
            display: flex;
            flex-direction: column;
            gap: 1rem;
            margin-bottom: 2rem;
        }

        .role-option {
            display: flex;
            align-items: center;
            padding: 1rem 1.5rem;
            background: var(--gray-light);
            border-radius: 10px;
            cursor: pointer;
            transition: var(--transition);
            border: 2px solid transparent;
        }

        .role-option:hover {
            background: rgba(46, 125, 50, 0.1);
            border-color: var(--primary);
        }

        .role-option.selected {
            background: rgba(46, 125, 50, 0.15);
            border-color: var(--primary);
        }

        .role-option input[type="radio"] {
            margin-right: 1rem;
            accent-color: var(--primary);
        }

        .role-icon {
            margin-right: 1rem;
            font-size: 1.5rem;
            color: var(--primary);
        }

        .role-text {
            flex: 1;
            text-align: left;
        }

        .role-title {
            font-weight: 600;
            color: var(--primary-dark);
        }

        .role-desc {
            font-size: 0.9rem;
            color: var(--text-light);
        }

        .login-btn {
            width: 100%;
            padding: 1rem;
            font-size: 1.1rem;
            margin-top: 1rem;
        }

        /* Footer */
        footer {
            background: var(--primary-dark);
            color: var(--white);
            padding: 4rem 0 2rem;
            position: relative;
        }

        footer::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 320"><path fill="%231B5E20" fill-opacity="0.3" d="M0,192L48,197.3C96,203,192,213,288,229.3C384,245,480,267,576,261.3C672,256,768,224,864,218.7C960,213,1056,235,1152,229.3C1248,224,1344,192,1392,176L1440,160L1440,320L1392,320C1344,320,1248,320,1152,320C1056,320,960,320,864,320C768,320,672,320,576,320C480,320,384,320,288,320C192,320,96,320,48,320L0,320Z"></path></svg>');
            background-size: cover;
            background-position: bottom;
        }

        .footer-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 3rem;
            position: relative;
            z-index: 1;
        }

        .footer-col h3 {
            font-family: 'Montserrat', sans-serif;
            font-weight: 700;
            font-size: 1.3rem;
            margin-bottom: 1.5rem;
            position: relative;
        }

        .footer-col h3::after {
            content: '';
            position: absolute;
            bottom: -10px;
            left: 0;
            width: 40px;
            height: 3px;
            background: var(--secondary);
        }

        .footer-links {
            display: flex;
            flex-direction: column;
            gap: 0.8rem;
        }

        .footer-link {
            color: rgba(255, 255, 255, 0.8);
            transition: var(--transition);
            position: relative;
            padding-left: 0;
        }

        .footer-link:hover {
            color: var(--secondary);
            padding-left: 10px;
        }

        .footer-link::before {
            content: '›';
            position: absolute;
            left: -10px;
            opacity: 0;
            transition: var(--transition);
        }

        .footer-link:hover::before {
            left: 0;
            opacity: 1;
        }

        .footer-social {
            display: flex;
            gap: 1rem;
            margin-top: 1.5rem;
        }

        .social-icon {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
        }

        .social-icon:hover {
            background: var(--secondary);
            transform: translateY(-3px);
        }

        .footer-newsletter p {
            margin-bottom: 1.5rem;
            line-height: 1.6;
            color: rgba(255, 255, 255, 0.8);
        }

        .newsletter-form {
            display: flex;
            gap: 0.5rem;
        }

        .newsletter-input {
            flex: 1;
            padding: 0.8rem 1rem;
            border: none;
            border-radius: 50px;
            outline: none;
            font-family: inherit;
        }

        .newsletter-btn {
            padding: 0.8rem 1.5rem;
            border-radius: 50px;
            border: none;
            background: var(--secondary);
            color: var(--white);
            cursor: pointer;
            transition: var(--transition);
        }

        .newsletter-btn:hover {
            background: #e65100;
        }

        .footer-bottom {
            text-align: center;
            margin-top: 4rem;
            padding-top: 2rem;
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            color: rgba(255, 255, 255, 0.6);
            font-size: 0.9rem;
            position: relative;
            z-index: 1;
        }

        /* Back to Top Button */
        .back-to-top {
            position: fixed;
            bottom: 30px;
            right: 30px;
            width: 50px;
            height: 50px;
            background: var(--gradient-primary);
            color: var(--white);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
            box-shadow: 0 4px 15px rgba(46, 125, 50, 0.3);
            cursor: pointer;
            transition: var(--transition);
            z-index: 999;
            opacity: 0;
            visibility: hidden;
        }

        .back-to-top.show {
            opacity: 1;
            visibility: visible;
        }

        .back-to-top:hover {
            transform: translateY(-5px);
            box-shadow: 0 6px 20px rgba(46, 125, 50, 0.4);
        }

        /* Responsive Styles */
        @media (max-width: 992px) {
            .hero-content {
                flex-direction: column;
                text-align: center;
            }
            
            .hero-cta {
                justify-content: center;
            }
            
            .impact-content {
                flex-direction: column;
            }
            
            .hero-title {
                font-size: 2.8rem;
            }
            
            .hero-subtitle {
                max-width: 100%;
            }
        }

        @media (max-width: 768px) {
            .nav-menu {
                position: fixed;
                top: 0;
                left: -100%;
                background: var(--white);
                width: 80%;
                height: 100vh;
                flex-direction: column;
                padding: 5rem 2rem 2rem;
                box-shadow: var(--shadow);
                transition: 0.4s;
                z-index: 999;
            }
            
            .nav-menu.active {
                left: 0;
            }
            
            .mobile-menu-btn {
                display: block;
            }
            
            .step-card {
                min-width: 100%;
                margin-bottom: 1.5rem;
            }
            
            .testimonial-card {
                min-width: 100%;
            }
            
            .hero-title {
                font-size: 2.3rem;
            }
            
            .section-title {
                font-size: 2rem;
            }
            
            .stats-container {
                gap: 1rem;
            }
            
            .stat-item {
                min-width: 140px;
                padding: 1rem;
            }
            
            .stat-number {
                font-size: 2rem;
            }
        }

        @media (max-width: 576px) {
            .hero-cta {
                flex-direction: column;
                width: 100%;
            }
            
            .hero-cta .btn {
                width: 100%;
                justify-content: center;
            }
            
            .stats-container {
                flex-direction: column;
                gap: 1rem;
            }
            
            .impact-stats {
                grid-template-columns: 1fr;
            }
            
            .newsletter-form {
                flex-direction: column;
            }
            
            .hero {
                padding: 4rem 0 2rem;
            }
            
            .section {
                padding: 3rem 0;
            }
            
            .login-box {
                padding: 2rem;
            }
        }

        /* Animation Keyframes */
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @keyframes slideInLeft {
            from { opacity: 0; transform: translateX(-50px); }
            to { opacity: 1; transform: translateX(0); }
        }

        @keyframes slideInRight {
            from { opacity: 0; transform: translateX(50px); }
            to { opacity: 1; transform: translateX(0); }
        }

        .animated {
            animation: fadeIn 1s ease forwards;
        }

        .slide-left {
            animation: slideInLeft 1s ease forwards;
        }

        .slide-right {
            animation: slideInRight 1s ease forwards;
        }

        .delay-1 { animation-delay: 0.2s; }
        .delay-2 { animation-delay: 0.4s; }
        .delay-3 { animation-delay: 0.6s; }

        /* Loading Animation */
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid rgba(255,255,255,.3);
            border-radius: 50%;
            border-top-color: #fff;
            animation: spin 1s ease-in-out infinite;
            margin-right: 10px;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }
    </style>
</head>
<body>
    <!-- Header -->
    <header>
        <div class="container header-container">
            <div class="logo">
                <div class="logo-icon">
                    <svg width="40" height="40" viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg">
                        <!-- Bread Half (Left) -->
                        <path d="M50 90 C 20 65, 5 45, 10 25 C 15 5, 40 10, 50 30 Z" fill="#FFA726"/>
                        <!-- Apple Half (Right) -->
                        <path d="M50 90 C 80 65, 95 45, 90 25 C 85 5, 60 10, 50 30 Z" fill="#EF5350"/>
                        <!-- Leaf -->
                        <path d="M50 30 C 50 15, 65 10, 65 20 C 65 30, 50 30, 50 30 Z" fill="#4CAF50"/>
                        <!-- Bread crust texture -->
                        <circle cx="25" cy="40" r="3" fill="#E65100" opacity="0.3"/>
                        <circle cx="35" cy="55" r="2" fill="#E65100" opacity="0.3"/>
                        <circle cx="20" cy="55" r="2.5" fill="#E65100" opacity="0.3"/>
                        <!-- Apple shine -->
                        <path d="M75 30 C 80 35, 80 45, 75 50" stroke="white" stroke-width="3" stroke-linecap="round" fill="none" opacity="0.6"/>
                    </svg>
                </div>
                <div class="logo-text">Care<span>Bites</span></div>
            </div>
            
            <nav>
                <ul class="nav-menu">
                    <li><a href="#" class="nav-link active">Home</a></li>
                    <li><a href="#how-it-works" class="nav-link">How It Works</a></li>
                    <li><a href="#impact" class="nav-link">Impact</a></li>
                    <li><a href="#testimonials" class="nav-link">Testimonials</a></li>
                    <li><a href="#login" class="nav-link">Join Us</a></li>
                </ul>
                <div class="mobile-menu-btn">
                    <i class="fas fa-bars"></i>
                </div>
            </nav>
        </div>
    </header>

    <!-- Hero Section -->
    <section class="hero">
        <div class="hero-bg-slider">
            <div class="hero-bg-slide active" style="background-image: url('https://images.unsplash.com/photo-1593113563332-9694e9efee20?q=80&w=2070&auto=format&fit=crop');"></div>
            <div class="hero-bg-slide" style="background-image: url('https://images.unsplash.com/photo-1542838132-92c53300491e?q=80&w=2070&auto=format&fit=crop');"></div>
            <div class="hero-bg-slide" style="background-image: url('https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=2070&auto=format&fit=crop');"></div>
            <div class="hero-bg-slide" style="background-image: url('https://images.unsplash.com/photo-1599059813005-11265ba4b4ce?q=80&w=2070&auto=format&fit=crop');"></div>
            <div class="hero-bg-slide" style="background-image: url('https://images.unsplash.com/photo-1596526131083-04578153c3ec?q=80&w=2070&auto=format&fit=crop');"></div>
        </div>
        <div class="hero-overlay"></div>
        
        <div class="container hero-content">
            <div class="hero-text slide-left">
                <h1 class="hero-title">Share Food, <span>Save Lives</span></h1>
                <p class="hero-subtitle">Join the mission to reduce food waste and feed the hungry. Together we can make a difference in our communities one meal at a time.</p>
                <div class="hero-cta">
                    <a href="#login" class="btn btn-primary"><i class="fas fa-hand-holding-heart"></i> Donate Now</a>
                    <a href="#how-it-works" class="btn btn-secondary" style="color: white; border-color: white;"><i class="fas fa-info-circle"></i> Learn More</a>
                    <a href="#impact" class="btn btn-accent"><i class="fas fa-chart-line"></i> See Impact</a>
                </div>
            </div>
            <div class="hero-image slide-right">
                <div class="slider-container" id="heroSlider">
                    <img src="https://images.unsplash.com/photo-1593113563332-9694e9efee20?q=80&w=800&auto=format&fit=crop" class="slide" data-status="active">
                    <img src="https://images.unsplash.com/photo-1542838132-92c53300491e?q=80&w=800&auto=format&fit=crop" class="slide" data-status="next">
                    <img src="https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=800&auto=format&fit=crop" class="slide" data-status="hidden">
                    <img src="https://images.unsplash.com/photo-1599059813005-11265ba4b4ce?q=80&w=800&auto=format&fit=crop" class="slide" data-status="hidden">
                    <img src="https://images.unsplash.com/photo-1596526131083-04578153c3ec?q=80&w=800&auto=format&fit=crop" class="slide" data-status="prev">
                </div>
                <div class="floating-elements" style="z-index: 4;">
                    <div class="floating-element"><i class="fas fa-apple-alt"></i></div>
                    <div class="floating-element"><i class="fas fa-bread-slice"></i></div>
                    <div class="floating-element"><i class="fas fa-carrot"></i></div>
                </div>
            </div>
        </div>
        
        <div class="container stats-container">
            <div class="stat-item animated delay-1">
                <div class="stat-number">5,000+</div>
                <div class="stat-text">Meals Shared</div>
            </div>
            <div class="stat-item animated delay-1">
                <div class="stat-number">200+</div>
                <div class="stat-text">Active Donors</div>
            </div>
            <div class="stat-item animated delay-2">
                <div class="stat-number">50+</div>
                <div class="stat-text">Partner NGOs</div>
            </div>
            <div class="stat-item animated delay-2">
                <div class="stat-number">15</div>
                <div class="stat-text">Cities</div>
            </div>
        </div>
    </section>

    <!-- How It Works Section -->
    <section id="how-it-works" class="section">
        <div class="container">
            <h2 class="section-title">How It Works</h2>
            <p class="section-subtitle">Our simple four-step process makes it easy for anyone to contribute to reducing food waste and helping those in need.</p>
            <div class="steps-container">
                <div class="step-card animated">
                    <div class="step-number">1</div>
                    <div class="step-icon">
                        <i class="fas fa-user-plus"></i>
                    </div>
                    <h3 class="step-title">Register</h3>
                    <p class="step-description">Sign up as a donor, NGO, or administrator based on your role in the food sharing ecosystem.</p>
                </div>
                
                <div class="step-card animated delay-1">
                    <div class="step-number">2</div>
                    <div class="step-icon">
                        <i class="fas fa-utensils"></i>
                    </div>
                    <h3 class="step-title">Share Food</h3>
                    <p class="step-description">Post details about excess food you have available. Our system matches it with nearby needs.</p>
                </div>
                
                <div class="step-card animated delay-2">
                    <div class="step-number">3</div>
                    <div class="step-icon">
                        <i class="fas fa-truck"></i>
                    </div>
                    <h3 class="step-title">Coordinate Pickup</h3>
                    <p class="step-description">Arrange a convenient time for food pickup or delivery with verified partners.</p>
                </div>
                
                <div class="step-card animated delay-3">
                    <div class="step-number">4</div>
                    <div class="step-icon">
                        <i class="fas fa-heart"></i>
                    </div>
                    <h3 class="step-title">Make an Impact</h3>
                    <p class="step-description">Your donation helps feed those in need and reduces food waste in your community.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Impact Section -->
    <section id="impact" class="impact">
        <div class="container">
            <h2 class="section-title">Our Impact</h2>
            <p class="section-subtitle" style="color: rgba(255,255,255,0.8);">Since our founding, CareBites has facilitated the redistribution of surplus food to those in need, creating a sustainable solution to both hunger and food waste.</p>
            <div class="impact-content">
                <div class="impact-text">
                    <div class="impact-stats">
                        <div class="impact-stat">
                            <div class="impact-number">12,500+</div>
                            <div class="stat-text">Lbs of Food Saved</div>
                        </div>
                        <div class="impact-stat">
                            <div class="impact-number">3,200+</div>
                            <div class="stat-text">People Fed Weekly</div>
                        </div>
                        <div class="impact-stat">
                            <div class="impact-number">65%</div>
                            <div class="stat-text">Reduction in Waste</div>
                        </div>
                        <div class="impact-stat">
                            <div class="impact-number">150+</div>
                            <div class="stat-text">Participating Businesses</div>
                        </div>
                    </div>
                </div>
                <div class="impact-image">
                    <img src="https://images.unsplash.com/photo-1553909489-cd47e0907980?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80" alt="Impact" class="impact-img">
                </div>
            </div>
        </div>
    </section>

    <!-- Testimonials Section -->
    <section id="testimonials" class="section">
        <div class="container">
            <h2 class="section-title">What People Say</h2>
            <p class="section-subtitle">Hear from our community members about their experiences with CareBites.</p>
            <div class="testimonials-container">
                <div class="testimonial-card animated">
                    <div class="quote-icon"><i class="fas fa-quote-right"></i></div>
                    <p class="testimonial-text">CareBites has made it so easy for our restaurant to donate excess food. We're now able to contribute to our community without any hassle.</p>
                    <div class="testimonial-author">
                        <img src="IMG_20240306_165939_781.jpg" alt="User" class="author-avatar">
                        <div class="author-details">
                            <div class="author-name">Madhan Kumar J M</div>
                            <div class="author-role">Restaurant Owner</div>
                        </div>
                    </div>
                </div>
                
                <div class="testimonial-card animated delay-1">
                    <div class="quote-icon"><i class="fas fa-quote-right"></i></div>
                    <p class="testimonial-text">As a small NGO, CareBites has been a game-changer for us. We can now reliably provide nutritious meals to the people we serve.</p>
                    <div class="testimonial-author">
                        <img src="https://randomuser.me/api/portraits/women/44.jpg" alt="User" class="author-avatar">
                        <div class="author-details">
                            <div class="author-name">Sarah Johnson</div>
                            <div class="author-role">NGO Director</div>
                        </div>
                    </div>
                </div>
                
                <div class="testimonial-card animated delay-2">
                    <div class="quote-icon"><i class="fas fa-quote-right"></i></div>
                    <p class="testimonial-text">I was struggling to make ends meet after losing my job. The meals I receive through CareBites have been a lifesaver for me and my family.</p>
                    <div class="testimonial-author">
                        <img src="https://randomuser.me/api/portraits/women/68.jpg" alt="User" class="author-avatar">
                        <div class="author-details">
                            <div class="author-name">Maria Rodriguez</div>
                            <div class="author-role">Community Member</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Login Section -->
    <section id="login" class="login-section">
        <div class="container">
            <div class="login-box animated">
                <h2 class="login-title">Join Our Community</h2>
                <p class="login-description">Select your role to login or register and start making a difference today</p>
                
                <div class="role-selector">
                    <label class="role-option">
                        <input type="radio" name="role" value="user">
                        <div class="role-icon"><i class="fas fa-user"></i></div>
                        <div class="role-text">
                            <div class="role-title">User (Donor)</div>
                            <div class="role-desc">Individual or business who wants to donate excess food</div>
                        </div>
                    </label>

                    <label class="role-option">
                        <input type="radio" name="role" value="ngo">
                        <div class="role-icon"><i class="fas fa-hands-helping"></i></div>
                        <div class="role-text">
                            <div class="role-title">NGO</div>
                            <div class="role-desc">Organization that distributes food to those in need</div>
                        </div>
                    </label>

                    <label class="role-option">
                        <input type="radio" name="role" value="admin">
                        <div class="role-icon"><i class="fas fa-cog"></i></div>
                        <div class="role-text">
                            <div class="role-title">Administrator</div>
                            <div class="role-desc">System administrator managing the platform</div>
                        </div>
                    </label>

                    <label class="role-option">
                        <input type="radio" name="role" value="delivery">
                        <div class="role-icon"><i class="fas fa-truck"></i></div>
                        <div class="role-text">
                            <div class="role-title">Delivery Partner</div>
                            <div class="role-desc">Responsible for picking up and delivering donated food</div>
                        </div>
                    </label>
                </div>
                
                <button class="btn btn-primary login-btn" onclick="loginRedirect()"><i class="fas fa-sign-in-alt"></i> Continue to Login</button>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer>
        <div class="container">
            <div class="footer-container">
                <div class="footer-col">
                    <h3>CareBites</h3>
                    <p style="margin-bottom: 1.5rem; line-height: 1.6; color: rgba(255, 255, 255, 0.8);">Connecting excess food with hunger needs in communities across the globe.</p>
                    <div class="footer-social">
                        <a href="#" class="social-icon"><i class="fab fa-facebook-f"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-twitter"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-instagram"></i></a>
                        <a href="#" class="social-icon"><i class="fab fa-linkedin-in"></i></a>
                    </div>
                </div>
                
                <div class="footer-col">
                    <h3>Quick Links</h3>
                    <ul class="footer-links">
                        <li><a href="#" class="footer-link">Home</a></li>
                        <li><a href="#how-it-works" class="footer-link">How It Works</a></li>
                        <li><a href="#impact" class="footer-link">Our Impact</a></li>
                        <li><a href="#testimonials" class="footer-link">Testimonials</a></li>
                        <li><a href="#login" class="footer-link">Join Us</a></li>
                    </ul>
                </div>
                
                <div class="footer-col">
                    <h3>Resources</h3>
                    <ul class="footer-links">
                        <li><a href="#" class="footer-link">Blog</a></li>
                        <li><a href="#" class="footer-link">FAQ</a></li>
                        <li><a href="#" class="footer-link">Support</a></li>
                        <li><a href="#" class="footer-link">Partners</a></li>
                        <li><a href="#" class="footer-link">Contact Us</a></li>
                    </ul>
                </div>
                
                <div class="footer-col">
                    <h3>Newsletter</h3>
                    <p>Subscribe to our newsletter to get updates on our latest initiatives and impact reports.</p>
                    <form class="newsletter-form">
                        <input type="email" class="newsletter-input" placeholder="Your Email Address">
                        <button type="submit" class="newsletter-btn">Subscribe</button>
                    </form>
                </div>
            </div>
            
            <div class="footer-bottom">
                <p>&copy; 2025 CareBites. All rights reserved. Built with compassion and community.</p>
            </div>
        </div>
    </footer>

    <!-- Back to Top Button -->
    <div class="back-to-top">
        <i class="fas fa-chevron-up"></i>
    </div>

    <script>
        function loginRedirect() {
            const role = document.querySelector('input[name="role"]:checked');
            if (role) {
                // Add loading animation
                const btn = document.querySelector('.login-btn');
                const originalText = btn.innerHTML;
                btn.innerHTML = '<span class="loading"></span> Redirecting...';
                btn.disabled = true;
                
                setTimeout(() => {
                    window.location.href = "Login.jsp?role=" + role.value;
                }, 1000);
            } else {
                alert("Please select a role to proceed.");
            }
        }
        
        // Mobile menu toggle
        const menuBtn = document.querySelector('.mobile-menu-btn');
        const navMenu = document.querySelector('.nav-menu');
        
        menuBtn.addEventListener('click', () => {
            navMenu.classList.toggle('active');
            menuBtn.querySelector('i').classList.toggle('fa-bars');
            menuBtn.querySelector('i').classList.toggle('fa-times');
        });
        
        // Close mobile menu when clicking on a link
        document.querySelectorAll('.nav-link').forEach(link => {
            link.addEventListener('click', () => {
                navMenu.classList.remove('active');
                menuBtn.querySelector('i').classList.add('fa-bars');
                menuBtn.querySelector('i').classList.remove('fa-times');
            });
        });
        
        // Header scroll effect
        window.addEventListener('scroll', () => {
            const header = document.querySelector('header');
            if (window.scrollY > 50) {
                header.classList.add('scrolled');
            } else {
                header.classList.remove('scrolled');
            }
        });
        
        // Back to top button
        const backToTopButton = document.querySelector('.back-to-top');
        
        window.addEventListener('scroll', () => {
            if (window.pageYOffset > 300) {
                backToTopButton.classList.add('show');
            } else {
                backToTopButton.classList.remove('show');
            }
        });
        
        backToTopButton.addEventListener('click', () => {
            window.scrollTo({
                top: 0,
                behavior: 'smooth'
            });
        });
        
        // Role selection styling
        document.querySelectorAll('.role-option').forEach(option => {
            option.addEventListener('click', function() {
                document.querySelectorAll('.role-option').forEach(opt => {
                    opt.classList.remove('selected');
                });
                this.classList.add('selected');
                this.querySelector('input[type="radio"]').checked = true;
            });
        });
        
        // Animation on scroll
        document.addEventListener('DOMContentLoaded', function() {
            const animatedElements = document.querySelectorAll('.animated, .slide-left, .slide-right');
            
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.style.opacity = 1;
                        entry.target.style.transform = 'translate(0, 0)';
                    }
                });
            }, { threshold: 0.1 });
            
            animatedElements.forEach(element => {
                element.style.opacity = 0;
                if (element.classList.contains('slide-left')) {
                    element.style.transform = 'translateX(-50px)';
                } else if (element.classList.contains('slide-right')) {
                    element.style.transform = 'translateX(50px)';
                } else {
                    element.style.transform = 'translateY(20px)';
                }
                observer.observe(element);
            });
            
            // Smooth scrolling for anchor links
            document.querySelectorAll('a[href^="#"]').forEach(anchor => {
                anchor.addEventListener('click', function (e) {
                    e.preventDefault();
                    
                    const targetId = this.getAttribute('href');
                    if (targetId === '#') return;
                    
                    const targetElement = document.querySelector(targetId);
                    if (targetElement) {
                        window.scrollTo({
                            top: targetElement.offsetTop - 80,
                            behavior: 'smooth'
                        });
                    }
                });
            });
            
            // Triple Layer Background Slider
            function initBgSlider() {
                const bgSlides = document.querySelectorAll('.hero-bg-slide');
                let currentSlide = 0;
                
                setInterval(() => {
                    bgSlides[currentSlide].classList.remove('active');
                    currentSlide = (currentSlide + 1) % bgSlides.length;
                    bgSlides[currentSlide].classList.add('active');
                }, 5000);
            }
            initBgSlider();

            // Triple Layer Stack Slider (Right side)
            function initStackSlider() {
                const slides = document.querySelectorAll('#heroSlider .slide');
                if(slides.length === 0) return;
                
                function nextSlide() {
                    const activeIndex = Array.from(slides).findIndex(s => s.dataset.status === 'active');
                    const nextIndex = (activeIndex + 1) % slides.length;
                    const prevIndex = (activeIndex - 1 + slides.length) % slides.length;
                    const nextNextIndex = (nextIndex + 1) % slides.length;
                    
                    slides.forEach(s => s.dataset.status = 'hidden');
                    slides[nextIndex].dataset.status = 'active';
                    slides[nextNextIndex].dataset.status = 'next';
                    slides[activeIndex].dataset.status = 'prev';
                }
                
                setInterval(nextSlide, 3500);
            }
            initStackSlider();
            
            // Active navigation link highlighting
            const sections = document.querySelectorAll('section');
            const navLinks = document.querySelectorAll('.nav-link');
            
            window.addEventListener('scroll', () => {
                let current = '';
                
                sections.forEach(section => {
                    const sectionTop = section.offsetTop;
                    const sectionHeight = section.clientHeight;
                    if (pageYOffset >= sectionTop - 100) {
                        current = section.getAttribute('id');
                    }
                });
                
                navLinks.forEach(link => {
                    link.classList.remove('active');
                    if (link.getAttribute('href') === `#${current}`) {
                        link.classList.add('active');
                    }
                });
            });
        });
    </script>
</body>
</html>