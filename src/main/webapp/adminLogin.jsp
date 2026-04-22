<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Admin Login – Online Voting System</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
  <div class="container">
    <div class="form-card">
      <div class="text-center mb-2">
        <span style="font-size:2.5rem;">🛡️</span>
      </div>
      <h2>Admin Portal</h2>
      <p class="text-center text-muted-custom mb-4" style="font-size:.9rem;">Restricted access – Authorized personnel only</p>

      <% String err = (String) request.getAttribute("error"); if (err != null) { %>
      <div class="alert-danger-custom auto-dismiss mb-4">
        <i class="bi bi-shield-exclamation me-2"></i><%= err %>
      </div>
      <% } %>

      <div class="alert-success-custom mb-4" style="font-size:.82rem;">
        <i class="bi bi-info-circle me-1"></i>
        Default credentials: <strong>admin</strong> / <strong>Admin@123</strong>
      </div>

      <form action="AdminLoginServlet" method="post">
        <div class="mb-3">
          <label for="username">Admin Username</label>
          <div class="input-group-icon">
            <i class="bi bi-person-badge"></i>
            <input type="text" id="username" name="username" class="form-control-custom" placeholder="admin" required>
          </div>
        </div>
        <div class="mb-4">
          <label for="password">Password</label>
          <div class="input-group-icon">
            <i class="bi bi-lock-fill"></i>
            <input type="password" id="password" name="password" class="form-control-custom" placeholder="Admin password" required>
          </div>
        </div>
        <button type="submit" class="btn-gold w-100" style="padding:13px;">
          <i class="bi bi-shield-lock me-2"></i>Enter Admin Panel
        </button>
      </form>

      <p class="text-center mt-4" style="color:var(--text-muted); font-size:.85rem;">
        <a href="index.jsp" class="text-muted-custom">← Back to Home</a>
      </p>
    </div>
  </div>
</div>

<%@ include file="footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
