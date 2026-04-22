<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, com.voting.db.DBConnection, java.util.*" %>
<%
  if (session == null || session.getAttribute("adminId") == null) {
    response.sendRedirect("adminLogin.jsp");
    return;
  }

  List<Object[]> candidates = new ArrayList<>();
  try (Connection con = DBConnection.getConnection();
       PreparedStatement ps = con.prepareStatement("SELECT id, name, party, symbol, photo FROM candidates ORDER BY id DESC");
       ResultSet rs = ps.executeQuery()) {
    while (rs.next()) {
      candidates.add(new Object[]{
        rs.getInt("id"), rs.getString("name"),
        rs.getString("party"), rs.getString("symbol"), rs.getString("photo")
      });
    }
  } catch (Exception ignored) {}

  String msg = request.getParameter("msg");
  String err = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Manage Candidates – Admin</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<div class="admin-wrapper">
  <%-- Sidebar --%>
  <aside class="sidebar">
    <div class="sidebar-logo">
      <div class="logo-text">🗳️ VoteSystem</div>
      <div class="logo-sub">Administration Panel</div>
    </div>
    <nav class="sidebar-nav">
      <div class="sidebar-section">Main</div>
      <a href="adminDashboard.jsp"><i class="bi bi-grid-1x2"></i>Dashboard</a>
      <div class="sidebar-section">Management</div>
      <a href="manageCandidates.jsp" class="active"><i class="bi bi-people"></i>Candidates</a>
      <a href="manageUsers.jsp"><i class="bi bi-person-lines-fill"></i>Users</a>
      <a href="manageVotes.jsp"><i class="bi bi-hand-index-thumb"></i>Votes</a>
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
      <h1>Manage Candidates</h1>
      <p>Add, edit or remove election candidates.</p>
    </div>

    <% if (msg != null) { %>
    <div class="alert-success-custom auto-dismiss mb-4">
      <i class="bi bi-check-circle me-2"></i>
      <% if("added".equals(msg)) out.print("Candidate added successfully!");
         else if("updated".equals(msg)) out.print("Candidate updated!");
         else if("deleted".equals(msg)) out.print("Candidate deleted."); %>
    </div>
    <% } %>
    <% if (err != null) { %>
    <div class="alert-danger-custom auto-dismiss mb-4"><i class="bi bi-exclamation-triangle me-2"></i><%= err %></div>
    <% } %>

    <!-- Add Button -->
    <div class="d-flex justify-content-end mb-3">
      <button class="btn-primary-custom" data-bs-toggle="modal" data-bs-target="#addModal"
              style="border-radius:8px; padding:10px 22px;">
        <i class="bi bi-plus-lg me-2"></i>Add Candidate
      </button>
    </div>

    <!-- ─── Candidates table ─── -->
    <div class="table-wrap">
      <table class="table-custom">
        <thead>
          <tr><th>#</th><th>Photo</th><th>Name</th><th>Party</th><th>Symbol</th><th>Actions</th></tr>
        </thead>
        <tbody>
          <% if (candidates.isEmpty()) { %>
          <tr><td colspan="6" class="text-center" style="color:var(--text-muted); padding:30px;">No candidates yet. Add one above.</td></tr>
          <% } %>
          <% for (Object[] c : candidates) {
               int cId = (int) c[0]; String cName=(String)c[1]; String cParty=(String)c[2];
               String cSym=(String)c[3]; String cPhoto=(String)c[4]; %>
          <tr>
            <td><%= cId %></td>
            <td>
              <% if (cPhoto != null && !cPhoto.equals("default.png")) { %>
                <img src="images/candidates/<%= cPhoto %>" style="width:44px; height:44px; object-fit:cover; border-radius:50%; border:2px solid var(--border);">
              <% } else { %>
                <span style="font-size:2rem;">👤</span>
              <% } %>
            </td>
            <td><strong><%= cName %></strong></td>
            <td><%= cParty %></td>
            <td><%= cSym %></td>
            <td>
              <button class="btn-success-custom btn-sm me-1"
                      style="padding:6px 14px; font-size:.8rem;"
                      onclick="openEdit(<%= cId %>, '<%= cName.replace("'","\\'") %>', '<%= cParty.replace("'","\\'") %>', '<%= cSym.replace("'","\\'") %>')">
                <i class="bi bi-pencil"></i> Edit
              </button>
              <a href="CandidateServlet?action=delete&id=<%= cId %>"
                 onclick="return confirm('Delete <%= cName %>?')"
                 class="btn-danger-custom" style="text-decoration:none; padding:6px 14px; font-size:.8rem;">
                <i class="bi bi-trash"></i> Delete
              </a>
            </td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </main>
</div>

<!-- ─── Add Modal ─── -->
<div class="modal fade" id="addModal" tabindex="-1">
  <div class="modal-dialog">
    <div class="modal-content modal-custom">
      <div class="modal-header">
        <h5 class="modal-title text-white">➕ Add New Candidate</h5>
        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
      </div>
      <form action="CandidateServlet" method="post" enctype="multipart/form-data">
        <input type="hidden" name="action" value="add">
        <div class="modal-body d-flex flex-column gap-3">
          <div><label>Full Name</label>
            <input type="text" name="name" class="form-control-custom" placeholder="Candidate Name" required></div>
          <div><label>Party Name</label>
            <input type="text" name="party" class="form-control-custom" placeholder="Political Party" required></div>
          <div><label>Symbol / Emoji</label>
            <input type="text" name="symbol" class="form-control-custom" placeholder="e.g. 🌟 Star" required></div>
          <div><label>Photo (optional, max 2MB)</label>
            <input type="file" name="photo" class="form-control-custom" accept="image/*" style="padding:8px;"></div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn-outline-custom" data-bs-dismiss="modal" style="padding:9px 20px;">Cancel</button>
          <button type="submit" class="btn-primary-custom" style="padding:9px 24px;">Add Candidate</button>
        </div>
      </form>
    </div>
  </div>
</div>

<!-- ─── Edit Modal ─── -->
<div class="modal fade" id="editModal" tabindex="-1">
  <div class="modal-dialog">
    <div class="modal-content modal-custom">
      <div class="modal-header">
        <h5 class="modal-title text-white">✏️ Edit Candidate</h5>
        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
      </div>
      <form action="CandidateServlet" method="post" enctype="multipart/form-data">
        <input type="hidden" name="action" value="edit">
        <input type="hidden" name="id"     id="editId">
        <div class="modal-body d-flex flex-column gap-3">
          <div><label>Full Name</label>
            <input type="text" name="name" id="editName" class="form-control-custom" required></div>
          <div><label>Party Name</label>
            <input type="text" name="party" id="editParty" class="form-control-custom" required></div>
          <div><label>Symbol / Emoji</label>
            <input type="text" name="symbol" id="editSymbol" class="form-control-custom" required></div>
          <div><label>New Photo (optional)</label>
            <input type="file" name="photo" class="form-control-custom" accept="image/*" style="padding:8px;"></div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn-outline-custom" data-bs-dismiss="modal" style="padding:9px 20px;">Cancel</button>
          <button type="submit" class="btn-success-custom" style="padding:9px 24px;">Save Changes</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
<script>
function openEdit(id, name, party, symbol) {
  document.getElementById('editId').value     = id;
  document.getElementById('editName').value   = name;
  document.getElementById('editParty').value  = party;
  document.getElementById('editSymbol').value = symbol;
  new bootstrap.Modal(document.getElementById('editModal')).show();
}
</script>
</body>
</html>
