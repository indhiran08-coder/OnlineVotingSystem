<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Online Voting System – Secure Digital Elections</title>
  <meta name="description" content="A secure, transparent, and modern online voting platform. Register, log in, vote, and see real-time results.">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<!-- ═══════════════════════════ HERO ═══════════════════════════ -->
<section class="hero">
  <div class="container position-relative">
    <div class="row align-items-center g-5">
      <div class="col-lg-6">
        <span class="hero-badge">🗳️ Digital Democracy</span>
        <h1 class="hero-title">Vote Securely,<br>Anytime, Anywhere</h1>
        <p class="hero-subtitle mt-3 mb-5">
          A transparent, tamper-proof voting platform built for the modern world.
          Register in seconds, cast your vote with confidence, and watch results live.
        </p>
        <div class="d-flex flex-wrap gap-3">
          <a href="register.jsp" class="btn-primary-custom" style="text-decoration:none; border-radius:8px; padding:12px 32px; font-size:1rem;">
            <i class="bi bi-person-plus me-2"></i>Register to Vote
          </a>
          <a href="login.jsp" class="btn-outline-custom" style="text-decoration:none; border-radius:8px; padding:12px 32px; font-size:1rem;">
            <i class="bi bi-box-arrow-in-right me-2"></i>Voter Login
          </a>
        </div>
        <div class="d-flex gap-4 mt-5">
          <div>
            <div class="stat-value" style="font-size:1.8rem; font-weight:800; background: linear-gradient(135deg,var(--accent),var(--gold)); -webkit-background-clip:text; -webkit-text-fill-color:transparent;">100%</div>
            <div style="color:var(--text-muted); font-size:.8rem;">Secure</div>
          </div>
          <div>
            <div class="stat-value" style="font-size:1.8rem; font-weight:800; background: linear-gradient(135deg,var(--accent),var(--gold)); -webkit-background-clip:text; -webkit-text-fill-color:transparent;">1-Vote</div>
            <div style="color:var(--text-muted); font-size:.8rem;">Per User</div>
          </div>
          <div>
            <div class="stat-value" style="font-size:1.8rem; font-weight:800; background: linear-gradient(135deg,var(--accent),var(--gold)); -webkit-background-clip:text; -webkit-text-fill-color:transparent;">Live</div>
            <div style="color:var(--text-muted); font-size:.8rem;">Results</div>
          </div>
        </div>
      </div>
      <div class="col-lg-6 text-center d-none d-lg-block">
        <div class="hero-graphic">🗳️</div>
      </div>
    </div>
  </div>
</section>

<!-- ═══════════════════════════ FEATURES ═══════════════════════════ -->
<section class="section-pad">
  <div class="container">
    <div class="text-center mb-5">
      <h2 class="section-title">Why Choose <span>VoteSystem?</span></h2>
      <p style="color:var(--text-muted)">Everything you need for a fair and secure election.</p>
    </div>
    <div class="row g-4">
      <div class="col-md-4">
        <div class="feature-card">
          <div class="icon">🔒</div>
          <h5>Tamper-Proof Security</h5>
          <p>PreparedStatements prevent SQL injection. Session-based authentication secures every route.</p>
        </div>
      </div>
      <div class="col-md-4">
        <div class="feature-card">
          <div class="icon">⚡</div>
          <h5>One Click Voting</h5>
          <p>Simple candidate cards, one-click vote, and instant confirmation — all in seconds.</p>
        </div>
      </div>
      <div class="col-md-4">
        <div class="feature-card">
          <div class="icon">📊</div>
          <h5>Live Results</h5>
          <p>Real-time charts show vote counts, percentages, and winner highlights as votes come in.</p>
        </div>
      </div>
      <div class="col-md-4">
        <div class="feature-card">
          <div class="icon">🛡️</div>
          <h5>One Vote Per Person</h5>
          <p>Database constraints and session checks ensure every voter can only submit once.</p>
        </div>
      </div>
      <div class="col-md-4">
        <div class="feature-card">
          <div class="icon">🖥️</div>
          <h5>Admin Control Panel</h5>
          <p>Full admin dashboard: manage candidates, users, start/stop elections, and clear votes.</p>
        </div>
      </div>
      <div class="col-md-4">
        <div class="feature-card">
          <div class="icon">📱</div>
          <h5>Mobile Responsive</h5>
          <p>Optimised for every screen size — desktop, tablet, and smartphone.</p>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- ═══════════════════════════ HOW IT WORKS ═══════════════════════════ -->
<section class="section-pad" style="background: linear-gradient(135deg, rgba(67,97,238,.06), transparent);">
  <div class="container">
    <div class="text-center mb-5">
      <h2 class="section-title">How It <span>Works</span></h2>
    </div>
    <div class="row g-4 justify-content-center">
      <div class="col-md-3 text-center">
        <div style="width:64px; height:64px; background: linear-gradient(135deg, var(--accent), var(--accent-alt)); border-radius:50%; display:flex; align-items:center; justify-content:center; margin: 0 auto 16px; font-size:1.5rem; font-weight:800; color:#fff;">1</div>
        <h6 class="fw-700">Register</h6>
        <p style="color:var(--text-muted); font-size:.9rem;">Create your voter account with a valid Voter ID</p>
      </div>
      <div class="col-md-1 d-none d-md-flex align-items-center justify-content-center" style="color:var(--text-muted); font-size:1.5rem;">→</div>
      <div class="col-md-3 text-center">
        <div style="width:64px; height:64px; background: linear-gradient(135deg, var(--accent), var(--accent-alt)); border-radius:50%; display:flex; align-items:center; justify-content:center; margin: 0 auto 16px; font-size:1.5rem; font-weight:800; color:#fff;">2</div>
        <h6 class="fw-700">Login</h6>
        <p style="color:var(--text-muted); font-size:.9rem;">Sign in securely with your email and password</p>
      </div>
      <div class="col-md-1 d-none d-md-flex align-items-center justify-content-center" style="color:var(--text-muted); font-size:1.5rem;">→</div>
      <div class="col-md-3 text-center">
        <div style="width:64px; height:64px; background: linear-gradient(135deg, var(--gold), #f3722c); border-radius:50%; display:flex; align-items:center; justify-content:center; margin: 0 auto 16px; font-size:1.5rem; font-weight:800; color:#111;">3</div>
        <h6 class="fw-700">Vote</h6>
        <p style="color:var(--text-muted); font-size:.9rem;">Choose your candidate and cast your vote</p>
      </div>
    </div>
  </div>
</section>

<!-- ═══════════════════════════ CTA ═══════════════════════════ -->
<section class="section-pad">
  <div class="container text-center">
    <div class="glass-card d-inline-block px-5 py-5" style="max-width:700px; width:100%;">
      <h2 class="section-title mb-3">Ready to <span>Make Your Voice Heard?</span></h2>
      <p style="color:var(--text-muted); margin-bottom:32px;">Join thousands of voters in shaping the future through secure digital democracy.</p>
      <div class="d-flex justify-content-center gap-3 flex-wrap">
        <a href="register.jsp" class="btn-primary-custom" style="text-decoration:none; border-radius:8px; padding:14px 36px; font-size:1rem;">Get Started →</a>
        <a href="result.jsp"   class="btn-outline-custom" style="text-decoration:none; border-radius:8px; padding:14px 36px; font-size:1rem;">View Results</a>
      </div>
    </div>
  </div>
</section>

<%@ include file="footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
