<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, com.voting.db.DBConnection" %>
<%
  /* ── Session guard ── */
  if (session == null || session.getAttribute("userId") == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  String userName = (String) session.getAttribute("userName");
  boolean hasVoted = (boolean) session.getAttribute("hasVoted");

  /* ── Fetch election status ── */
  String electionStatus = "CLOSED";
  try (Connection con = DBConnection.getConnection();
       PreparedStatement ps = con.prepareStatement("SELECT status FROM election_status WHERE id=1");
       ResultSet rs = ps.executeQuery()) {
    if (rs.next()) electionStatus = rs.getString("status");
  } catch (Exception e) { /* handle silently */ }

  /* ── Fetch candidates ── */
  java.util.List<Object[]> candidates = new java.util.ArrayList<>();
  try (Connection con = DBConnection.getConnection();
       PreparedStatement ps = con.prepareStatement("SELECT id, name, party, symbol, photo FROM candidates ORDER BY name");
       ResultSet rs = ps.executeQuery()) {
    while (rs.next()) {
      candidates.add(new Object[]{
        rs.getInt("id"), rs.getString("name"),
        rs.getString("party"), rs.getString("symbol"), rs.getString("photo")
      });
    }
  } catch (Exception e) { /* handle silently */ }

  boolean electionOpen = "OPEN".equals(electionStatus);
  String errorParam = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Voter Dashboard – Online Voting System</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
  <div class="container">

    <!-- ─── Welcome bar ─── -->
    <div class="d-flex flex-wrap align-items-center justify-content-between mb-5 gap-3">
      <div>
        <h1 style="font-size:1.8rem; font-weight:800;">
          Welcome, <span style="background:linear-gradient(90deg,var(--accent),var(--gold)); -webkit-background-clip:text; -webkit-text-fill-color:transparent;"><%= userName %></span> 👋
        </h1>
        <p style="color:var(--text-muted);">
          <% if (hasVoted) { %>
            <i class="bi bi-check-circle-fill text-success me-1"></i>You have already cast your vote. Thank you!
          <% } else { %>
            <i class="bi bi-hand-index-thumb me-1"></i>Cast your vote below when the election is open.
          <% } %>
        </p>
      </div>
      <div>
        <% if (electionOpen) { %>
          <span class="status-banner open"><span class="pulse"></span>Election is OPEN</span>
        <% } else { %>
          <span class="status-banner closed"><i class="bi bi-lock-fill me-1"></i>Election is CLOSED</span>
        <% } %>
      </div>
    </div>

    <!-- ─── Error alerts ─── -->
    <% if ("already_voted".equals(errorParam)) { %>
    <div class="alert-danger-custom auto-dismiss mb-4"><i class="bi bi-x-circle me-2"></i>You have already voted.</div>
    <% } else if ("election_closed".equals(errorParam)) { %>
    <div class="alert-danger-custom auto-dismiss mb-4"><i class="bi bi-lock me-2"></i>The election is currently closed.</div>
    <% } else if ("vote_failed".equals(errorParam)) { %>
    <div class="alert-danger-custom auto-dismiss mb-4"><i class="bi bi-exclamation-triangle me-2"></i>Vote submission failed. Please try again.</div>
    <% } %>

    <!-- ─── Candidate cards ─── -->
    <h2 class="section-title mb-1">Candidates</h2>
    <p style="color:var(--text-muted); margin-bottom:32px;">
      <% if (!electionOpen) { %>
        Voting is disabled – the election has not started yet or has ended.
      <% } else if (hasVoted) { %>
        You've already voted. Results will be announced once the election closes.
      <% } else { %>
        Select a candidate and click <strong>Vote</strong> to cast your ballot.
      <% } %>
    </p>

    <% if (candidates.isEmpty()) { %>
    <div class="glass-card text-center p-5">
      <div style="font-size:3rem; margin-bottom:16px;">🗳️</div>
      <h5>No candidates available yet.</h5>
      <p style="color:var(--text-muted);">The admin has not added any candidates. Check back soon.</p>
    </div>
    <% } else { %>
    <div class="row g-4">
      <% for (Object[] c : candidates) {
           int cId       = (int)    c[0];
           String cName  = (String) c[1];
           String cParty = (String) c[2];
           String cSym   = (String) c[3];
           String cPhoto = (String) c[4];
           boolean canVote = electionOpen && !hasVoted;
      %>
      <div class="col-sm-6 col-lg-4">
        <div class="candidate-card">
          <div class="candidate-img-wrap">
            <% if (cPhoto != null && !cPhoto.equals("default.png")) { %>
              <img src="images/candidates/<%= cPhoto %>" alt="<%= cName %>">
            <% } else { %>
              <span class="no-photo">👤</span>
            <% } %>
          </div>
          <div class="candidate-body">
            <div class="candidate-name"><%= cName %></div>
            <div class="candidate-party"><i class="bi bi-flag-fill me-1" style="color:var(--accent)"></i><%= cParty %></div>
            <div class="candidate-symbol" title="Symbol"><%= cSym %></div>

            <% if (hasVoted) { %>
              <div class="voted-badge"><i class="bi bi-check-circle-fill me-1"></i>Voted</div>
            <% } else if (!electionOpen) { %>
              <button class="vote-btn" disabled>Election Closed</button>
            <% } else { %>
              <form action="VoteServlet" method="post" class="vote-form" data-candidate="<%= cName %>">
                <input type="hidden" name="candidateId" value="<%= cId %>">
                <button type="submit" class="vote-btn">
                  <i class="bi bi-hand-thumbs-up me-1"></i>Vote for <%= cName.split(" ")[0] %>
                </button>
              </form>
            <% } %>
          </div>
        </div>
      </div>
      <% } %>
    </div>
    <% } %>

    <!-- ─── Results link ─── -->
    <div class="text-center mt-5">
      <a href="result.jsp" class="btn-outline-custom" style="text-decoration:none; padding:12px 30px;">
        <i class="bi bi-bar-chart-line me-2"></i>View Live Results
      </a>
    </div>

  </div>
</div>

<%@ include file="footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
