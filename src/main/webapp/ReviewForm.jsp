<%-- Show only if donation is delivered and review not yet submitted --%>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<c:if test="${donation.status == 'DELIVERED' && !donation.reviewSubmitted}">
  <%-- Debug output to verify values --%>
  <p>Debug: donationId = ${param.donationId}</p>
  <p>Debug: reviewerId = ${param.reviewerId}</p>
  <p>Debug: revieweeId = ${param.revieweeId}</p>

  <form action="submitReview" method="post" onsubmit="return validateReviewForm();">
    <input type="hidden" name="donationId" value="${param.donationId}" />
    <input type="hidden" name="reviewerId" value="${param.reviewerId}" />
    <input type="hidden" name="revieweeId" value="${param.revieweeId}" />

    <label for="rating">Rating:</label>
    <select name="rating" required>
      <option value="">Select rating</option>
      <option value="5">⭐⭐⭐⭐⭐</option>
      <option value="4">⭐⭐⭐⭐</option>
      <option value="3">⭐⭐⭐</option>
      <option value="2">⭐⭐</option>
      <option value="1">⭐</option>
    </select>

    <label for="comment">Comment (optional):</label>
    <textarea name="comment" rows="3" cols="40" placeholder="Share your experience..."></textarea>

    <label for="tags">Tags:</label><br/>
    <input type="checkbox" name="tags" value="On time" /> On time
    <input type="checkbox" name="tags" value="Friendly" /> Friendly
    <input type="checkbox" name="tags" value="Helpful" /> Helpful

    <br/><br/>
    <button type="submit">Submit Review</button>
  </form>

  <script>
    function validateReviewForm() {
      const rating = document.querySelector('select[name="rating"]').value;
      if (!rating) {
        alert("Please select a rating before submitting.");
        return false;
      }
      return true;
    }
  </script>
</c:if>