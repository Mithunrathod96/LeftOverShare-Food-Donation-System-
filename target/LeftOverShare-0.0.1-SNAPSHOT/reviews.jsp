<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reviews - CareBites</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&family=Montserrat:wght@700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #4CAF50;
            --primary-light: #E8F5E9;
            --primary-dark: #388E3C;
            --secondary: #2196F3;
            --accent: #FF9800;
            --danger: #F44336;
            --background: #f8fafc;
            --white: #ffffff;
            --text-dark: #1e293b;
            --text-light: #64748b;
            --shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            --border-radius: 12px;
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--background);
            color: var(--text-dark);
            line-height: 1.6;
        }

        .container {
            width: 100%;
            max-width: 1000px;
            margin: 0 auto;
            padding: 2rem 20px;
        }

        /* Header Style */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2.5rem;
            animation: fadeIn 0.8s ease;
        }

        .page-title {
            font-family: 'Montserrat', sans-serif;
            font-weight: 800;
            font-size: 2.2rem;
            color: var(--primary-dark);
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .page-title i {
            color: var(--accent);
        }

        /* Nav Buttons */
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 22px;
            border-radius: 50px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.95rem;
            transition: var(--transition);
            border: none;
        }

        .btn-outline {
            background-color: transparent;
            border: 2px solid var(--primary);
            color: var(--primary);
        }

        .btn-outline:hover {
            background-color: var(--primary);
            color: white;
            transform: translateY(-2px);
        }

        /* Reviews Card */
        .reviews-container {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow);
            overflow: hidden;
            animation: fadeIn 1s ease;
        }

        .reviews-header {
            background-color: var(--primary-light);
            padding: 1.5rem 2rem;
            border-bottom: 1px solid rgba(76, 175, 80, 0.2);
            font-weight: 700;
            color: var(--primary-dark);
            font-size: 1.1rem;
        }

        /* Table Design */
        .reviews-table {
            width: 100%;
            border-collapse: collapse;
        }

        .reviews-table th {
            padding: 1.2rem 1.5rem;
            text-align: left;
            background-color: #f1f5f9;
            color: var(--text-light);
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            font-weight: 600;
        }

        .reviews-table td {
            padding: 1.5rem;
            border-bottom: 1px solid #e2e8f0;
            vertical-align: middle;
        }

        .reviews-table tr:last-child td {
            border-bottom: none;
        }

        .reviews-table tr:hover {
            background-color: rgba(76, 175, 80, 0.03);
        }

        /* Star Rating Visual */
        .star-rating {
            color: var(--accent);
            display: flex;
            gap: 2px;
        }

        /* Tag Style */
        .tag-badge {
            display: inline-block;
            background-color: #f1f5f9;
            color: var(--text-light);
            padding: 4px 10px;
            border-radius: 4px;
            font-size: 0.75rem;
            font-weight: 500;
            margin: 2px;
        }

        .comment-text {
            color: #334155;
            font-weight: 500;
        }

        .timestamp {
            color: var(--text-light);
            font-size: 0.85rem;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 5rem 2rem;
            color: var(--text-light);
        }

        .empty-state i {
            font-size: 4rem;
            color: #e2e8f0;
            margin-bottom: 1.5rem;
        }
        
        .empty-state h3 {
            margin-bottom: 0.5rem;
            color: var(--text-dark);
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @media (max-width: 768px) {
            .page-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1.5rem;
            }
            .reviews-table thead {
                display: none; /* Mobile view might need card-based layout instead of table */
            }
        }
    </style>
</head>
<body>

<div class="container">
    <div class="page-header">
        <h1 class="page-title"><i class="fas fa-star"></i> My Reviews</h1>
        <a href="ngoDashboard.jsp" class="btn btn-outline">
            <i class="fas fa-arrow-left"></i> Back to Dashboard
        </a>
    </div>

    <div class="reviews-container">
        <div class="reviews-header">
            Feedback Summary
        </div>
        
        <div class="table-responsive">
            <table class="reviews-table">
                <thead>
                    <tr>
                        <th style="width: 15%">Rating</th>
                        <th style="width: 45%">Feedback</th>
                        <th style="width: 20%">Tags</th>
                        <th style="width: 20%">Date</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${not empty reviewList}">
                            <c:forEach var="review" items="${reviewList}">
                                <tr>
                                    <td>
                                        <div class="star-rating">
                                            <c:forEach begin="1" end="${review.rating}">
                                                <i class="fas fa-star"></i>
                                            </c:forEach>
                                            <c:forEach begin="${review.rating + 1}" end="5">
                                                <i class="far fa-star"></i>
                                            </c:forEach>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="comment-text">${review.comment}</div>
                                    </td>
                                    <td>
                                        <div class="tags-row">
                                            <c:forTokens var="tag" items="${review.tags}" delims=",">
                                                <span class="tag-badge">${tag}</span>
                                            </c:forTokens>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="timestamp">
                                            <i class="far fa-calendar-alt"></i> ${review.createdAt}
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td colspan="4">
                                    <div class="empty-state">
                                        <i class="fas fa-comment-slash"></i>
                                        <h3>No reviews yet</h3>
                                        <p>Feedback will appear here once your contributions are received.</p>
                                    </div>
                                </td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>
