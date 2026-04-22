<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Voter Login – Online Voting System</title>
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
        <span style="font-size:2.5rem;">🔐</span>
      </div>
      <h2>Voter Login</h2>
      <p class="text-center text-muted-custom mb-4" style="font-size:.9rem;">Sign in to access your voter dashboard</p>

      <%-- Success after registration --%>
      <% if ("1".equals(request.getParameter("registered"))) { %>
      <div class="alert-success-custom auto-dismiss mb-4">
        <i class="bi bi-check-circle me-2"></i>Registration successful! Please log in.
      </div>
      <% } %>

      <%-- Error --%>
      <% String err = (String) request.getAttribute("error"); if (err != null) { %>
      <div class="alert-danger-custom auto-dismiss mb-4">
        <i class="bi bi-exclamation-triangle me-2"></i><%= err %>
      </div>
      <% } %>

      <form action="LoginServlet" method="post">
        <div class="mb-3">
          <label for="email">Email Address</label>
          <div class="input-group-icon">
            <i class="bi bi-envelope"></i>
            <input type="email" id="email" name="email" class="form-control-custom" placeholder="voter@example.com" required>
          </div>
        </div>
        <div class="mb-4">
          <label for="password">Password</label>
          <div class="input-group-icon">
            <i class="bi bi-lock"></i>
            <input type="password" id="password" name="password" class="form-control-custom" placeholder="Your password" required>
          </div>
        </div>
        <button type="submit" class="btn-primary-custom w-100" style="padding:13px;">
          <i class="bi bi-box-arrow-in-right me-2"></i>Sign In
        </button>
      </form>

      <p class="text-center mt-4" style="color:var(--text-muted); font-size:.9rem;">
        New here? <a href="register.jsp" class="text-accent fw-600">Register to Vote</a>
      </p>
      <p class="text-center mt-2" style="color:var(--text-muted); font-size:.85rem;">
        Admin? <a href="adminLogin.jsp" class="text-gold">Admin Login →</a>
      </p>
    </div>
  </div>
</div>

<%@ include file="footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
