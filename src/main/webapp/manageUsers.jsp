<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, com.voting.db.DBConnection, java.util.*" %>
<%
  if (session == null || session.getAttribute("adminId") == null) {
    response.sendRedirect("adminLogin.jsp");
    return;
  }

  List<Object[]> users = new ArrayList<>();
  String search = request.getParameter("search");
  String sql = search != null && !search.isEmpty()
    ? "SELECT id, name, email, age, voter_id, gender, has_voted, created_at FROM users WHERE name LIKE ? OR email LIKE ? OR voter_id LIKE ? ORDER BY id DESC"
    : "SELECT id, name, email, age, voter_id, gender, has_voted, created_at FROM users ORDER BY id DESC";

  try (Connection con = DBConnection.getConnection();
       PreparedStatement ps = con.prepareStatement(sql)) {
    if (search != null && !search.isEmpty()) {
      String q = "%" + search + "%";
      ps.setString(1, q); ps.setString(2, q); ps.setString(3, q);
    }
    ResultSet rs = ps.executeQuery();
    while (rs.next()) {
      users.add(new Object[]{
        rs.getInt("id"), rs.getString("name"), rs.getString("email"),
        rs.getInt("age"), rs.getString("voter_id"), rs.getString("gender"),
        rs.getInt("has_voted"), rs.getString("created_at")
      });
    }
  } catch (Exception ignored) {}

  String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Manage Users – Admin</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<div class="admin-wrapper">
  <aside class="sidebar">
    <div class="sidebar-logo">
      <div class="logo-text">🗳️ VoteSystem</div>
      <div class="logo-sub">Administration Panel</div>
    </div>
    <nav class="sidebar-nav">
      <div class="sidebar-section">Main</div>
      <a href="adminDashboard.jsp"><i class="bi bi-grid-1x2"></i>Dashboard</a>
      <div class="sidebar-section">Management</div>
      <a href="manageCandidates.jsp"><i class="bi bi-people"></i>Candidates</a>
      <a href="manageUsers.jsp" class="active"><i class="bi bi-person-lines-fill"></i>Users</a>
      <a href="manageVotes.jsp"><i class="bi bi-hand-index-thumb"></i>Votes</a>
      <a href="result.jsp"><i class="bi bi-bar-chart-line"></i>Results</a>
      <div class="sidebar-section">Election</div>
      <a href="ElectionServlet?action=open"  onclick="return confirm('Start?')"><i class="bi bi-play-circle"></i>Start Election</a>
      <a href="ElectionServlet?action=close" onclick="return confirm('Close?')"><i class="bi bi-stop-circle"></i>Close Election</a>
      <a href="ElectionServlet?action=reset" onclick="return confirm('Reset?')"><i class="bi bi-arrow-clockwise"></i>Reset</a>
      <div class="sidebar-section">Account</div>
      <a href="LogoutServlet"><i class="bi bi-box-arrow-left"></i>Logout</a>
    </nav>
  </aside>

  <main class="admin-content">
    <div class="admin-header">
      <h1>Manage Users</h1>
      <p>View, search, and manage registered voters.</p>
    </div>

    <% if ("deleted".equals(msg)) { %>
    <div class="alert-success-custom auto-dismiss mb-4"><i class="bi bi-check-circle me-2"></i>User deleted successfully.</div>
    <% } %>

    <!-- Search -->
    <form method="get" action="manageUsers.jsp" class="d-flex gap-2 mb-4">
      <div class="search-box flex-grow-1">
        <i class="bi bi-search"></i>
        <input type="text" name="search" value="<%= search != null ? search : "" %>"
               class="form-control-custom" placeholder="Search by name, email or voter ID…" style="padding-left:40px;">
      </div>
      <button type="submit" class="btn-primary-custom" style="padding:10px 20px; border-radius:8px;">Search</button>
      <% if (search != null && !search.isEmpty()) { %>
      <a href="manageUsers.jsp" class="btn-outline-custom" style="padding:10px 16px; text-decoration:none; border-radius:8px;">Clear</a>
      <% } %>
    </form>

    <!-- Table -->
    <div class="table-wrap">
      <table class="table-custom">
        <thead>
          <tr>
            <th>ID</th><th>Name</th><th>Email</th><th>Age</th><th>Voter ID</th>
            <th>Gender</th><th>Status</th><th>Registered</th><th>Action</th>
          </tr>
        </thead>
        <tbody>
          <% if (users.isEmpty()) { %>
          <tr><td colspan="9" class="text-center" style="color:var(--text-muted); padding:30px;">No users found.</td></tr>
          <% } %>
          <% for (Object[] u : users) { %>
          <tr class="searchable-row">
            <td><%= u[0] %></td>
            <td><strong><%= u[1] %></strong></td>
            <td><%= u[2] %></td>
            <td><%= u[3] %></td>
            <td><code style="color:var(--accent);"><%= u[4] %></code></td>
            <td><%= u[5] %></td>
            <td>
              <% if ((int) u[6] == 1) { %>
                <span class="badge-voted"><i class="bi bi-check-circle me-1"></i>Voted</span>
              <% } else { %>
                <span class="badge-not-voted"><i class="bi bi-clock me-1"></i>Not Voted</span>
              <% } %>
            </td>
            <td style="font-size:.82rem; color:var(--text-muted);"><%= u[7] %></td>
            <td>
              <a href="ElectionServlet?action=deleteUser&id=<%= u[0] %>"
                 onclick="return confirm('Delete user <%= u[1] %>?')"
                 class="btn-danger-custom" style="text-decoration:none; padding:6px 12px; font-size:.78rem;">
                <i class="bi bi-trash"></i>
              </a>
            </td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>

    <div class="mt-3" style="color:var(--text-muted); font-size:.85rem;">
      Showing <strong style="color:var(--text-light);"><%= users.size() %></strong> user(s).
    </div>
  </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
