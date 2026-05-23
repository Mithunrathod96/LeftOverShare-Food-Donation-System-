package com.leftovershare.model;

import java.sql.Timestamp;

public class Review {
  private int rating;
  private String comment;
  private String tags;
  private Timestamp createdAt;

  // Getters and setters
  public int getRating() { return rating; }
  public void setRating(int rating) { this.rating = rating; }

  public String getComment() { return comment; }
  public void setComment(String comment) { this.comment = comment; }

  public String getTags() { return tags; }
  public void setTags(String tags) { this.tags = tags; }

  public Timestamp getCreatedAt() { return createdAt; }
  public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}

