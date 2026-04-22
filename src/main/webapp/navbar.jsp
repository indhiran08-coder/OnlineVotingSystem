<%-- navbar.jsp – Shared navigation bar --%>
<nav class="navbar navbar-custom navbar-expand-lg">
  <div class="container">
    <a class="navbar-brand" href="index.jsp">
      <span class="navbar-brand-text">🗳️ VoteSystem</span>
    </a>
    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="collapse navbar-collapse" id="mainNav">
      <ul class="navbar-nav ms-auto align-items-lg-center gap-1">
        <li class="nav-item"><a class="nav-link" href="index.jsp">Home</a></li>
        <li class="nav-item"><a class="nav-link" href="result.jsp">Results</a></li>
        <%
          if (session != null && session.getAttribute("userId") != null) {
        %>
        <li class="nav-item"><a class="nav-link" href="dashboard.jsp">Dashboard</a></li>
        <li class="nav-item"><a class="btn btn-danger-custom ms-2" href="LogoutServlet">Logout</a></li>
        <%
          } else {
        %>
        <li class="nav-item"><a class="btn btn-primary-custom ms-2" href="login.jsp">Login</a></li>
        <li class="nav-item"><a class="btn btn-outline-custom ms-2" href="register.jsp">Register</a></li>
        <li class="nav-item"><a class="btn btn-gold ms-2" href="adminLogin.jsp">Admin</a></li>
        <%
          }
        %>
      </ul>
    </div>
  </div>
</nav>
