<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, com.voting.db.DBConnection, java.util.*" %>
<%
  if (session == null || session.getAttribute("adminId") == null) {
    response.sendRedirect("adminLogin.jsp");
    return;
  }

  List<Object[]> votes = new ArrayList<>();
  try (Connection con = DBConnection.getConnection();
       PreparedStatement ps = con.prepareStatement(
         "SELECT v.id, u.name AS voter_name, u.voter_id, c.name AS candidate_name, c.party, v.voted_at " +
         "FROM votes v " +
         "JOIN users u ON v.user_id = u.id " +
         "JOIN candidates c ON v.candidate_id = c.id " +
         "ORDER BY v.voted_at DESC");
       ResultSet rs = ps.executeQuery()) {
    while (rs.next()) {
      votes.add(new Object[]{
        rs.getInt("id"), rs.getString("voter_name"), rs.getString("voter_id"),
        rs.getString("candidate_name"), rs.getString("party"), rs.getString("voted_at")
      });
    }
  } catch (Exception ignored) {}
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Vote Records – Admin</title>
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
      <a href="manageUsers.jsp"><i class="bi bi-person-lines-fill"></i>Users</a>
      <a href="manageVotes.jsp" class="active"><i class="bi bi-hand-index-thumb"></i>Votes</a>
      <a href="result.jsp"><i class="bi bi-bar-chart-line"></i>Results</a>
      <div class="sidebar-section">Election</div>
      <a href="ElectionServlet?action=open"  onclick="return confirm('Start?')"><i class="bi bi-play-circle"></i>Start Election</a>
      <a href="ElectionServlet?action=close" onclick="return confirm('Close?')"><i class="bi bi-stop-circle"></i>Close Election</a>
      <a href="ElectionServlet?action=reset" onclick="return confirm('Reset all votes?')"><i class="bi bi-arrow-clockwise"></i>Reset</a>
      <div class="sidebar-section">Account</div>
      <a href="LogoutServlet"><i class="bi bi-box-arrow-left"></i>Logout</a>
    </nav>
  </aside>

  <main class="admin-content">
    <div class="admin-header">
      <h1>Vote Records</h1>
      <p>Audit log of all votes cast in this election. Total: <strong style="color:var(--accent);"><%= votes.size() %></strong></p>
    </div>

    <!-- Search -->
    <div class="search-box mb-4" style="max-width:400px;">
      <i class="bi bi-search"></i>
      <input type="text" id="tableSearch" class="form-control-custom" placeholder="Filter votes…" style="padding-left:40px;">
    </div>

    <div class="table-wrap">
      <table class="table-custom">
        <thead>
          <tr>
            <th>#</th><th>Voter Name</th><th>Voter ID</th>
            <th>Voted For</th><th>Party</th><th>Time</th>
          </tr>
        </thead>
        <tbody>
          <% if (votes.isEmpty()) { %>
          <tr><td colspan="6" class="text-center" style="color:var(--text-muted); padding:30px;">
            No votes cast yet.
          </td></tr>
          <% } %>
          <% for (Object[] v : votes) { %>
          <tr class="searchable-row">
            <td><%= v[0] %></td>
            <td><strong><%= v[1] %></strong></td>
            <td><code style="color:var(--accent);"><%= v[2] %></code></td>
            <td><strong><%= v[3] %></strong></td>
            <td><%= v[4] %></td>
            <td style="font-size:.82rem; color:var(--text-muted);"><%= v[5] %></td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
