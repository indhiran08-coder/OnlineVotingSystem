<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, com.voting.db.DBConnection, java.util.*" %>
<%
  /* ── Query results ── */
  List<Object[]> results  = new ArrayList<>();
  int totalVotes = 0;
  String winner  = "";
  int winnerMax  = 0;

  try (Connection con = DBConnection.getConnection();
       PreparedStatement ps = con.prepareStatement(
         "SELECT c.id, c.name, c.party, c.symbol, COUNT(v.id) AS vote_count " +
         "FROM candidates c LEFT JOIN votes v ON c.id = v.candidate_id " +
         "GROUP BY c.id ORDER BY vote_count DESC")) {
    ResultSet rs = ps.executeQuery();
    while (rs.next()) {
      int cnt = rs.getInt("vote_count");
      totalVotes += cnt;
      results.add(new Object[]{ rs.getString("name"), rs.getString("party"), rs.getString("symbol"), cnt });
    }
    if (!results.isEmpty()) {
      winnerMax = (int) results.get(0)[3];
      winner    = (String) results.get(0)[0];
    }
  } catch (Exception e) { /* handle silently */ }

  /* ── Pie chart colors ── */
  String[] chartColors = {"#4361ee","#f9c74f","#06d6a0","#ef233c","#7b2ff7","#f77f00"};
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Election Results – Online Voting System</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
  <div class="container">

    <div class="text-center mb-5">
      <h1 class="section-title">Election <span>Results</span></h1>
      <p style="color:var(--text-muted);">Live vote tallies — updated in real-time</p>
      <div class="mt-2">
        <span class="badge-open" style="font-size:.9rem;">
          Total Votes Cast: <strong style="color:var(--success); margin-left:6px;"><%= totalVotes %></strong>
        </span>
      </div>
    </div>

    <% if (results.isEmpty()) { %>
    <div class="glass-card text-center p-5">
      <div style="font-size:3rem; margin-bottom:16px;">📊</div>
      <h5>No votes yet.</h5>
      <p style="color:var(--text-muted);">Results will appear here once the election begins and voters cast their ballots.</p>
    </div>
    <% } else { %>

    <!-- ─── Winner banner ─── -->
    <% if (totalVotes > 0) { %>
    <div class="glass-card p-4 mb-5 text-center" style="border-color: var(--gold); box-shadow: 0 0 30px rgba(249,199,79,.2);">
      <div class="winner-crown">👑</div>
      <h3 style="font-weight:800; color:var(--gold); margin-top:8px;">Current Leader</h3>
      <h2 style="font-size:2rem; font-weight:800; color:#fff;"><%= winner %></h2>
      <p style="color:var(--text-muted);">with <strong style="color:var(--gold);"><%= winnerMax %></strong> votes</p>
    </div>
    <% } %>

    <div class="row g-4">
      <!-- ─── Bar results ─── -->
      <div class="col-lg-7">
        <div class="table-wrap p-4">
          <h5 class="fw-700 mb-4"><i class="bi bi-bar-chart me-2 text-accent"></i>Vote Breakdown</h5>
          <% int rank = 1;
             for (Object[] r : results) {
               String cName   = (String) r[0];
               String cParty  = (String) r[1];
               String cSym    = (String) r[2];
               int    cVotes  = (int)    r[3];
               double pct     = totalVotes > 0 ? (cVotes * 100.0 / totalVotes) : 0;
               boolean isWinner = rank == 1 && totalVotes > 0;
          %>
          <div class="result-card mb-3 <%= isWinner ? "winner" : "" %>">
            <div class="d-flex align-items-center justify-content-between mb-2">
              <div class="d-flex align-items-center gap-3">
                <div style="width:36px; height:36px; border-radius:50%; background:linear-gradient(135deg,var(--accent),var(--accent-alt)); display:flex; align-items:center; justify-content:center; font-weight:800; color:#fff;">
                  <%= rank %>
                </div>
                <div>
                  <div style="font-weight:700;"><%= cName %> <% if(isWinner) { %><span class="winner-crown" style="font-size:1rem;">👑</span><% } %></div>
                  <div style="font-size:.82rem; color:var(--text-muted);"><%= cParty %> · <%= cSym %></div>
                </div>
              </div>
              <div class="text-end">
                <div style="font-weight:700; font-size:1.1rem;"><%= cVotes %> votes</div>
                <div style="font-size:.82rem; color:var(--text-muted);"><%= String.format("%.1f", pct) %>%</div>
              </div>
            </div>
            <div class="progress-bar-custom">
              <div class="progress-fill" data-width="<%= (int) pct %>"></div>
            </div>
          </div>
          <% rank++; } %>
        </div>
      </div>

      <!-- ─── Pie chart ─── -->
      <div class="col-lg-5">
        <div class="table-wrap p-4 h-100 d-flex flex-column">
          <h5 class="fw-700 mb-4"><i class="bi bi-pie-chart me-2 text-accent"></i>Distribution</h5>
          <div class="d-flex justify-content-center flex-grow-1 align-items-center">
            <canvas id="resultPie" width="260" height="260"></canvas>
          </div>
          <!-- Legend -->
          <div class="mt-3 d-flex flex-column gap-2">
            <% for (int i = 0; i < results.size(); i++) {
                 String cName = (String) results.get(i)[0];
                 String col   = chartColors[i % chartColors.length]; %>
            <div class="d-flex align-items-center gap-2">
              <div style="width:14px; height:14px; border-radius:3px; background:<%= col %>;"></div>
              <span style="font-size:.85rem; color:var(--text-light);"><%= cName %></span>
            </div>
            <% } %>
          </div>
        </div>
      </div>
    </div>

    <!-- ─── Data table ─── -->
    <div class="table-wrap mt-5">
      <table class="table-custom">
        <thead>
          <tr>
            <th>#</th><th>Candidate</th><th>Party</th><th>Symbol</th><th>Votes</th><th>Percentage</th>
          </tr>
        </thead>
        <tbody>
          <% int idx = 1;
             for (Object[] r : results) {
               double pct = totalVotes > 0 ? ((int) r[3] * 100.0 / totalVotes) : 0; %>
          <tr>
            <td><%= idx++ %></td>
            <td><strong><%= r[0] %></strong> <% if (idx == 2 && totalVotes > 0) { %><span class="ms-1">👑</span><% } %></td>
            <td><%= r[1] %></td>
            <td><%= r[2] %></td>
            <td><strong><%= r[3] %></strong></td>
            <td><%= String.format("%.1f", pct) %>%</td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>

    <% } /* end if results not empty */ %>

    <div class="text-center mt-5">
      <a href="dashboard.jsp" class="btn-outline-custom" style="text-decoration:none; padding:12px 28px;">
        <i class="bi bi-arrow-left me-2"></i>Back to Dashboard
      </a>
    </div>
  </div>
</div>

<%@ include file="footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
<script>
  /* Build pie chart data from JSP */
  const labels = [<% for(int i=0;i<results.size();i++){%>"<%= results.get(i)[0] %>"<%= i<results.size()-1?",":"" %><% } %>];
  const values = [<% for(int i=0;i<results.size();i++){%><%= results.get(i)[3] %><%= i<results.size()-1?",":"" %><% } %>];
  const colors = ["#4361ee","#f9c74f","#06d6a0","#ef233c","#7b2ff7","#f77f00"];
  renderPieChart('resultPie', labels, values, colors.slice(0, values.length));
</script>
</body>
</html>
