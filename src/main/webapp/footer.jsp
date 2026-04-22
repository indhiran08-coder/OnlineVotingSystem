<%-- footer.jsp – Shared footer --%>
<footer>
  <div class="container">
    <div class="row g-4">
      <div class="col-md-4">
        <div class="footer-brand mb-2">🗳️ VoteSystem</div>
        <p>A secure, transparent, and modern online voting platform for fair democratic elections.</p>
      </div>
      <div class="col-md-4">
        <h6 class="text-white fw-700 mb-3">Quick Links</h6>
        <div class="d-flex flex-column gap-1">
          <a href="index.jsp"    class="footer-link">Home</a>
          <a href="register.jsp" class="footer-link">Register to Vote</a>
          <a href="login.jsp"    class="footer-link">Voter Login</a>
          <a href="result.jsp"   class="footer-link">Election Results</a>
          <a href="adminLogin.jsp" class="footer-link">Admin Panel</a>
        </div>
      </div>
      <div class="col-md-4">
        <h6 class="text-white fw-700 mb-3">Security</h6>
        <div class="d-flex flex-column gap-1">
          <span class="footer-link">✅ One person, one vote</span>
          <span class="footer-link">🔒 SQL-injection protected</span>
          <span class="footer-link">🛡️ Session validated</span>
          <span class="footer-link">📊 Real-time results</span>
        </div>
      </div>
    </div>
    <hr class="divider my-4">
    <p class="text-center mb-0" style="color: var(--text-muted); font-size: .83rem;">
      &copy; 2025 Online Voting System. Built with JSP · Servlet · JDBC · MySQL · Bootstrap
    </p>
  </div>
</footer>
