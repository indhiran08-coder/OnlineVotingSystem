<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Register – Online Voting System</title>
  <meta name="description" content="Register as a voter to participate in the online election.">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
  <div class="container">
    <div class="form-card" style="max-width:620px;">
      <div class="text-center mb-2">
        <span style="font-size:2.5rem;">📝</span>
      </div>
      <h2>Create Voter Account</h2>
      <p class="text-center text-muted-custom mb-4" style="font-size:.9rem;">Fill in your details to register as a voter</p>

      <%-- Error alert --%>
      <% String err = (String) request.getAttribute("error"); if (err != null) { %>
      <div class="alert-danger-custom auto-dismiss mb-4">
        <i class="bi bi-exclamation-triangle me-2"></i><%= err %>
      </div>
      <% } %>

      <form action="RegisterServlet" method="post" id="registerForm" novalidate>

        <!-- Full Name -->
        <div class="mb-3">
          <label for="name">Full Name <span style="color:var(--danger)">*</span></label>
          <div class="input-group-icon">
            <i class="bi bi-person"></i>
            <input type="text" id="name" name="name" class="form-control-custom" placeholder="John Doe" required
                   value="<%= request.getParameter("name") != null ? request.getParameter("name") : "" %>">
          </div>
        </div>

        <!-- Email -->
        <div class="mb-3">
          <label for="email">Email Address <span style="color:var(--danger)">*</span></label>
          <div class="input-group-icon">
            <i class="bi bi-envelope"></i>
            <input type="email" id="email" name="email" class="form-control-custom" placeholder="voter@example.com" required
                   value="<%= request.getParameter("email") != null ? request.getParameter("email") : "" %>">
          </div>
        </div>

        <!-- Password -->
        <div class="mb-1">
          <label for="password">Password <span style="color:var(--danger)">*</span></label>
          <div class="input-group-icon">
            <i class="bi bi-lock"></i>
            <input type="password" id="password" name="password" class="form-control-custom" placeholder="Min. 6 characters" required>
          </div>
        </div>
        <!-- Strength bar -->
        <div style="background:rgba(255,255,255,.06); border-radius:99px; height:5px; margin-bottom:12px; overflow:hidden;">
          <div id="pwdStrengthBar" style="height:100%; width:0; border-radius:99px; transition: all .3s;"></div>
        </div>

        <!-- Confirm Password -->
        <div class="mb-3">
          <label for="confirm_password">Confirm Password <span style="color:var(--danger)">*</span></label>
          <div class="input-group-icon">
            <i class="bi bi-lock-fill"></i>
            <input type="password" id="confirm_password" name="confirm_password" class="form-control-custom" placeholder="Repeat password" required>
          </div>
        </div>

        <!-- Age & Voter ID row -->
        <div class="row g-3 mb-3">
          <div class="col-sm-6">
            <label for="age">Age <span style="color:var(--danger)">*</span></label>
            <input type="number" id="age" name="age" class="form-control-custom" placeholder="18+" min="18" required
                   value="<%= request.getParameter("age") != null ? request.getParameter("age") : "" %>">
          </div>
          <div class="col-sm-6">
            <label for="voter_id">Voter ID <span style="color:var(--danger)">*</span></label>
            <input type="text" id="voter_id" name="voter_id" class="form-control-custom" placeholder="e.g. VOT12345" required
                   value="<%= request.getParameter("voter_id") != null ? request.getParameter("voter_id") : "" %>">
          </div>
        </div>

        <!-- Gender -->
        <div class="mb-4">
          <label for="gender">Gender <span style="color:var(--danger)">*</span></label>
          <select id="gender" name="gender" class="form-select-custom" required>
            <option value="" disabled selected>Select gender</option>
            <option value="Male">Male</option>
            <option value="Female">Female</option>
            <option value="Other">Other</option>
          </select>
        </div>

        <button type="submit" class="btn-primary-custom w-100" style="padding:13px;">
          <i class="bi bi-person-check me-2"></i>Create Account
        </button>
      </form>

      <p class="text-center mt-4" style="color:var(--text-muted); font-size:.9rem;">
        Already registered? <a href="login.jsp" class="text-accent fw-600">Sign In</a>
      </p>
    </div>
  </div>
</div>

<%@ include file="footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
<script>
/* Client-side validation */
document.getElementById('registerForm').addEventListener('submit', function(e) {
  const pwd = document.getElementById('password').value;
  const cpwd = document.getElementById('confirm_password').value;
  const age  = parseInt(document.getElementById('age').value);
  if (pwd !== cpwd) { e.preventDefault(); alert('Passwords do not match!'); return; }
  if (pwd.length < 6) { e.preventDefault(); alert('Password must be at least 6 characters.'); return; }
  if (age < 18)  { e.preventDefault(); alert('You must be 18 or older to register.'); return; }
});
</script>
</body>
</html>
