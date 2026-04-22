<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Vote Confirmed – Online Voting System</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%
  /* Redirect if not logged in */
  if (session == null || session.getAttribute("userId") == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  String userName = (String) session.getAttribute("userName");
%>

<!-- Confetti canvas -->
<canvas id="confettiCanvas" class="confetti"></canvas>

<%@ include file="navbar.jsp" %>

<div class="success-wrapper">
  <div class="text-center px-4">
    <div class="success-icon">✅</div>
    <h1 style="font-size:2.4rem; font-weight:800; margin:20px 0 12px;">
      Vote Cast Successfully!
    </h1>
    <p style="color:var(--text-muted); font-size:1.1rem; max-width:480px; margin: 0 auto 12px;">
      Thank you, <strong style="color:var(--gold)"><%= userName %></strong>!<br>
      Your vote has been recorded. The result will be announced once the election closes.
    </p>
    <div class="d-flex justify-content-center gap-3 mt-4 flex-wrap">
      <a href="result.jsp" class="btn-primary-custom" style="text-decoration:none; padding:12px 28px;">
        <i class="bi bi-bar-chart-line me-2"></i>View Results
      </a>
      <a href="dashboard.jsp" class="btn-outline-custom" style="text-decoration:none; padding:12px 28px;">
        <i class="bi bi-grid me-2"></i>Dashboard
      </a>
    </div>
    <!-- Checkered receipt box -->
    <div class="glass-card mt-5 px-5 py-4 d-inline-block" style="min-width:300px;">
      <div style="font-size:.8rem; color:var(--text-muted); text-transform:uppercase; letter-spacing:1px; margin-bottom:8px;">Voting Receipt</div>
      <div style="font-size:1rem; color:var(--text-light);">
        <i class="bi bi-person-circle me-2 text-accent"></i><strong><%= userName %></strong>
      </div>
      <div style="font-size:.85rem; color:var(--text-muted); margin-top:8px;">
        <i class="bi bi-calendar3 me-1"></i>
        <%= new java.text.SimpleDateFormat("dd MMM yyyy, HH:mm").format(new java.util.Date()) %>
      </div>
      <div class="mt-3" style="font-size:.85rem; color:var(--success);">
        <i class="bi bi-shield-check me-1"></i>Vote recorded and locked
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
