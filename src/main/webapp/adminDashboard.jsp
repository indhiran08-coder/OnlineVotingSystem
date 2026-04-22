<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, com.voting.db.DBConnection" %>
<%
  /* ── Admin session guard ── */
  if (session == null || session.getAttribute("adminId") == null) {
    response.sendRedirect("adminLogin.jsp");
    return;
  }
  String adminName = (String) session.getAttribute("adminName");

  /* ── Stats ── */
  int totalUsers = 0, totalCandidates = 0, totalVotes = 0;
  String electionStatus = "CLOSED";

  try (Connection con = DBConnection.getConnection()) {
    ResultSet rs;

    rs = con.prepareStatement("SELECT COUNT(*) FROM users").executeQuery();
    if (rs.next()) totalUsers = rs.getInt(1);

    rs = con.prepareStatement("SELECT COUNT(*) FROM candidates").executeQuery();
    if (rs.next()) totalCandidates = rs.getInt(1);

    rs = con.prepareStatement("SELECT COUNT(*) FROM votes").executeQuery();
    if (rs.next()) totalVotes = rs.getInt(1);

    rs = con.prepareStatement("SELECT status FROM election_status WHERE id=1").executeQuery();
    if (rs.next()) electionStatus = rs.getString("status");
  } catch (Exception ignored) {}

  String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Admin Dashboard – Online Voting System</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<div class="admin-wrapper">

  <%-- ═══ SIDEBAR ═══ --%>
  <aside class="sidebar">
    <div class="sidebar-logo">
      <div class="logo-text">🗳️ VoteSystem</div>
      <div class="logo-sub">Administration Panel</div>
    </div>
    <nav class="sidebar-nav">
      <div class="sidebar-section">Main</div>
      <a href="adminDashboard.jsp"   class="active"><i class="bi bi-grid-1x2"></i>Dashboard</a>
      <div class="sidebar-section">Management</div>
      <a href="manageCandidates.jsp"><i class="bi bi-people"></i>Candidates</a>
      <a href="manageUsers.jsp">     <i class="bi bi-person-lines-fill"></i>Users</a>
      <a href="manageVotes.jsp">     <i class="bi bi-hand-index-thumb"></i>Votes</a>
      <a href="result.jsp">          <i class="bi bi-bar-chart-line"></i>Results</a>
      <div class="sidebar-section">Election</div>
      <a href="ElectionServlet?action=open"  onclick="return confirm('Start the election?')">
        <i class="bi bi-play-circle"></i>Start Election</a>
      <a href="ElectionServlet?action=close" onclick="return confirm('Close the election?')">
        <i class="bi bi-stop-circle"></i>Close Election</a>
      <a href="ElectionServlet?action=reset" onclick="return confirm('Reset all votes? This cannot be undone!')">
        <i class="bi bi-arrow-clockwise"></i>Reset Election</a>
      <div class="sidebar-section">Account</div>
      <a href="LogoutServlet"><i class="bi bi-box-arrow-left"></i>Logout</a>
    </nav>
  </aside>

  <%-- ═══ MAIN CONTENT ═══ --%>
  <main class="admin-content">

    <div class="admin-header">
      <h1>Dashboard</h1>
      <p>Welcome back, <strong style="color:var(--accent)"><%= adminName %></strong> — here's your election overview.</p>
    </div>

    <!-- Alerts -->
    <% if (msg != null) { %>
    <div class="alert-success-custom auto-dismiss mb-4">
      <i class="bi bi-check-circle me-2"></i>
      <% if ("status_open".equals(msg))   out.print("Election started successfully!");
         else if ("status_closed".equals(msg)) out.print("Election closed.");
         else if ("reset".equals(msg))    out.print("Election reset. All votes cleared.");
         else                             out.print("Action completed."); %>
    </div>
    <% } %>

    <!-- ─── Stat cards ─── -->
    <div class="row g-4 mb-5">
      <div class="col-sm-6 col-xl-3">
        <div class="stat-card">
          <div class="stat-icon">👥</div>
          <div class="stat-value" data-target="<%= totalUsers %>">0</div>
          <div class="stat-label">Registered Voters</div>
        </div>
      </div>
      <div class="col-sm-6 col-xl-3">
        <div class="stat-card">
          <div class="stat-icon">🏆</div>
          <div class="stat-value" data-target="<%= totalCandidates %>">0</div>
          <div class="stat-label">Candidates</div>
        </div>
      </div>
      <div class="col-sm-6 col-xl-3">
        <div class="stat-card">
          <div class="stat-icon">🗳️</div>
          <div class="stat-value" data-target="<%= totalVotes %>">0</div>
          <div class="stat-label">Votes Cast</div>
        </div>
      </div>
      <div class="col-sm-6 col-xl-3">
        <div class="stat-card">
          <div class="stat-icon"><%= "OPEN".equals(electionStatus) ? "🟢" : "🔴" %></div>
          <div style="font-size:1.6rem; font-weight:800; color:<%= "OPEN".equals(electionStatus) ? "var(--success)" : "var(--danger)" %>; margin-bottom:4px;">
            <%= electionStatus %>
          </div>
          <div class="stat-label">Election Status</div>
        </div>
      </div>
    </div>

    <!-- ─── Quick action cards ─── -->
    <h5 class="fw-700 mb-3">Quick Actions</h5>
    <div class="row g-3 mb-5">
      <div class="col-sm-6 col-lg-3">
        <a href="manageCandidates.jsp" class="glass-card d-block p-4 text-center text-decoration-none">
          <div style="font-size:2rem; margin-bottom:8px;">👤</div>
          <div style="font-weight:600; color:var(--text-light);">Manage Candidates</div>
        </a>
      </div>
      <div class="col-sm-6 col-lg-3">
        <a href="manageUsers.jsp" class="glass-card d-block p-4 text-center text-decoration-none">
          <div style="font-size:2rem; margin-bottom:8px;">👥</div>
          <div style="font-weight:600; color:var(--text-light);">Manage Users</div>
        </a>
      </div>
      <div class="col-sm-6 col-lg-3">
        <a href="result.jsp" class="glass-card d-block p-4 text-center text-decoration-none">
          <div style="font-size:2rem; margin-bottom:8px;">📊</div>
          <div style="font-weight:600; color:var(--text-light);">View Results</div>
        </a>
      </div>
      <div class="col-sm-6 col-lg-3">
        <a href="manageVotes.jsp" class="glass-card d-block p-4 text-center text-decoration-none">
          <div style="font-size:2rem; margin-bottom:8px;">🗳️</div>
          <div style="font-weight:600; color:var(--text-light);">Vote Records</div>
        </a>
      </div>
    </div>

    <!-- ─── Election control ─── -->
    <h5 class="fw-700 mb-3">Election Control</h5>
    <div class="table-wrap p-4">
      <div class="d-flex align-items-center gap-3 flex-wrap">
        <div class="me-3">
          Current Status:
          <span class="<%= "OPEN".equals(electionStatus) ? "badge-open" : "badge-closed" %> ms-2">
            <%= electionStatus %>
          </span>
        </div>
        <a href="ElectionServlet?action=open"
           onclick="return confirm('Start the election for all voters?')"
           class="btn-success-custom" style="text-decoration:none; padding:10px 22px;">
          <i class="bi bi-play-circle me-1"></i>Start Election
        </a>
        <a href="ElectionServlet?action=close"
           onclick="return confirm('Close the election?')"
           class="btn-danger-custom" style="text-decoration:none; padding:10px 22px;">
          <i class="bi bi-stop-circle me-1"></i>Close Election
        </a>
        <a href="ElectionServlet?action=reset"
           onclick="return confirm('⚠️  This will DELETE all votes and reset the system. Are you sure?')"
           class="btn-outline-custom" style="text-decoration:none; padding:10px 22px; color:var(--gold); border-color:var(--gold);">
          <i class="bi bi-arrow-clockwise me-1"></i>Reset All
        </a>
      </div>
    </div>

  </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
