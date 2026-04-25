<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Objects" %>
<%
    // Guard: if no OTP in session, redirect to register
    String otpCode = (String) session.getAttribute("otp_code");
    if (otpCode == null) {
        response.sendRedirect("register.jsp");
        return;
    }
    String pendingEmail = (String) session.getAttribute("pending_email");
    // Mask email: show first 3 chars and domain only  e.g.  joh***@gmail.com
    String maskedEmail = "";
    if (pendingEmail != null && pendingEmail.contains("@")) {
        String local  = pendingEmail.substring(0, pendingEmail.indexOf('@'));
        String domain = pendingEmail.substring(pendingEmail.indexOf('@'));
        maskedEmail   = (local.length() > 3 ? local.substring(0, 3) : local) + "***" + domain;
    }
    String errMsg     = (String) request.getAttribute("error");
    String successMsg = (String) request.getAttribute("success");
    boolean expired   = Boolean.TRUE.equals(request.getAttribute("expired"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Verify Email – Online Voting System</title>
  <meta name="description" content="Enter the OTP sent to your email to complete voter registration.">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="css/style.css">
  <style>
    /* ── OTP digit boxes ─────────────────────────────────── */
    .otp-wrapper {
      display: flex;
      gap: 12px;
      justify-content: center;
      margin: 28px 0 32px;
    }
    .otp-digit {
      width: 54px;
      height: 62px;
      border: 2px solid rgba(124,58,237,.4);
      border-radius: 12px;
      background: rgba(15,23,42,.7);
      color: #a78bfa;
      font-size: 1.75rem;
      font-weight: 700;
      text-align: center;
      outline: none;
      transition: border-color .25s, box-shadow .25s, transform .15s;
      caret-color: #a78bfa;
    }
    .otp-digit:focus {
      border-color: #7c3aed;
      box-shadow: 0 0 0 3px rgba(124,58,237,.25);
      transform: translateY(-2px);
    }
    .otp-digit.filled {
      border-color: #a78bfa;
      background: rgba(124,58,237,.15);
    }
    /* ── Email badge ─────────────────────────────────────── */
    .email-badge {
      display: inline-flex;
      align-items: center;
      gap: 8px;
      background: rgba(124,58,237,.15);
      border: 1px solid rgba(124,58,237,.35);
      border-radius: 99px;
      padding: 6px 18px;
      color: #a78bfa;
      font-size: .875rem;
      font-weight: 600;
      margin-bottom: 8px;
    }
    /* ── Countdown timer ─────────────────────────────────── */
    #otpTimer {
      font-weight: 700;
      color: #a78bfa;
    }
    #otpTimer.warn {
      color: #f87171;
      animation: pulse 1s infinite;
    }
    @keyframes pulse {
      0%,100% { opacity:1; }
      50%      { opacity:.5; }
    }
    /* ── Resend link ─────────────────────────────────────── */
    #resendBtn {
      background: none;
      border: none;
      color: #a78bfa;
      cursor: pointer;
      font-weight: 600;
      text-decoration: underline;
      padding: 0;
      font-size: .9rem;
      transition: color .2s;
    }
    #resendBtn:hover  { color: #7c3aed; }
    #resendBtn:disabled { color: #475569; cursor: not-allowed; text-decoration: none; }

    /* ── Success alert ───────────────────────────────────── */
    .alert-success-custom {
      background: rgba(16,185,129,.12);
      border: 1px solid rgba(16,185,129,.35);
      border-radius: 10px;
      color: #34d399;
      padding: 12px 16px;
      font-size: .9rem;
      display: flex;
      align-items: center;
      gap: 8px;
    }
    /* ── Shake animation on error ────────────────────────── */
    @keyframes shake {
      0%,100% { transform: translateX(0); }
      20%,60% { transform: translateX(-6px); }
      40%,80% { transform: translateX(6px); }
    }
    .shake { animation: shake .4s ease; }
  </style>
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
  <div class="container">
    <div class="form-card" style="max-width:520px;">

      <!-- Icon & heading -->
      <div class="text-center mb-2">
        <div style="width:72px;height:72px;border-radius:50%;
                    background:linear-gradient(135deg,#7c3aed,#4f46e5);
                    display:flex;align-items:center;justify-content:center;
                    margin:0 auto 16px;box-shadow:0 8px 24px rgba(124,58,237,.4);">
          <i class="bi bi-shield-lock" style="font-size:1.8rem;color:#fff;"></i>
        </div>
        <h2 style="margin-bottom:8px;">Verify Your Email</h2>
        <p class="text-muted-custom" style="font-size:.9rem;">
          We've sent a 6-digit verification code to
        </p>
        <div class="email-badge">
          <i class="bi bi-envelope-check"></i>
          <%= maskedEmail %>
        </div>
        <p class="text-muted-custom" style="font-size:.82rem;margin-top:6px;">
          Code expires in: <span id="otpTimer">10:00</span>
        </p>
      </div>

      <!-- Error alert -->
      <% if (errMsg != null) { %>
      <div class="alert-danger-custom auto-dismiss mb-3" id="errorAlert">
        <i class="bi bi-exclamation-triangle me-2"></i><%= errMsg %>
      </div>
      <% } %>

      <!-- Success alert (resend) -->
      <% if (successMsg != null) { %>
      <div class="alert-success-custom mb-3">
        <i class="bi bi-check-circle"></i><%= successMsg %>
      </div>
      <% } %>

      <!-- OTP form -->
      <% if (!expired) { %>
      <form action="VerifyOtpServlet" method="post" id="otpForm" novalidate>
        <input type="hidden" name="action" value="verify">

        <p class="text-center text-muted-custom" style="font-size:.85rem;margin-bottom:0;">
          Enter the 6-digit code
        </p>

        <div class="otp-wrapper" id="otpBoxes">
          <input type="text" class="otp-digit" name="otp_digit" maxlength="1"
                 inputmode="numeric" pattern="[0-9]" id="d1" autocomplete="one-time-code">
          <input type="text" class="otp-digit" name="otp_digit" maxlength="1"
                 inputmode="numeric" pattern="[0-9]" id="d2">
          <input type="text" class="otp-digit" name="otp_digit" maxlength="1"
                 inputmode="numeric" pattern="[0-9]" id="d3">
          <input type="text" class="otp-digit" name="otp_digit" maxlength="1"
                 inputmode="numeric" pattern="[0-9]" id="d4">
          <input type="text" class="otp-digit" name="otp_digit" maxlength="1"
                 inputmode="numeric" pattern="[0-9]" id="d5">
          <input type="text" class="otp-digit" name="otp_digit" maxlength="1"
                 inputmode="numeric" pattern="[0-9]" id="d6">
        </div>

        <button type="submit" class="btn-primary-custom w-100" id="verifyBtn"
                style="padding:13px;" disabled>
          <i class="bi bi-shield-check me-2"></i>Verify &amp; Create Account
        </button>
      </form>
      <% } else { %>
      <!-- Expired – only show resend -->
      <div style="text-align:center;margin-top:16px;">
        <p class="text-muted-custom" style="font-size:.9rem;">Your OTP has expired.</p>
      </div>
      <% } %>

      <!-- Resend section -->
      <p class="text-center mt-4" style="color:var(--text-muted); font-size:.88rem;">
        Didn't receive the code?&nbsp;
        <form action="VerifyOtpServlet" method="post" style="display:inline;" id="resendForm">
          <input type="hidden" name="action" value="resend">
          <button type="submit" id="resendBtn" disabled>Resend OTP</button>
        </form>
      </p>

      <p class="text-center" style="color:var(--text-muted); font-size:.85rem;">
        <a href="register.jsp" class="text-accent fw-600">
          <i class="bi bi-arrow-left me-1"></i>Back to Registration
        </a>
      </p>
    </div>
  </div>
</div>

<%@ include file="footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
/* ── OTP digit boxes auto-advance ── */
const boxes = document.querySelectorAll('.otp-digit');
const verifyBtn = document.getElementById('verifyBtn');

boxes.forEach((box, i) => {
  box.addEventListener('input', e => {
    // Allow only digits
    box.value = box.value.replace(/\D/g, '').slice(-1);
    box.classList.toggle('filled', box.value !== '');

    if (box.value && i < boxes.length - 1) boxes[i + 1].focus();
    checkAllFilled();
  });

  box.addEventListener('keydown', e => {
    if (e.key === 'Backspace' && !box.value && i > 0) {
      boxes[i - 1].value = '';
      boxes[i - 1].classList.remove('filled');
      boxes[i - 1].focus();
      checkAllFilled();
    }
    // Allow paste on first box
    if (e.key === 'v' && (e.ctrlKey || e.metaKey)) return;
  });

  // Handle paste of full OTP
  box.addEventListener('paste', e => {
    e.preventDefault();
    const pasted = (e.clipboardData || window.clipboardData).getData('text').replace(/\D/g,'');
    [...pasted].slice(0, 6).forEach((ch, idx) => {
      if (boxes[idx]) {
        boxes[idx].value = ch;
        boxes[idx].classList.add('filled');
      }
    });
    const nextEmpty = [...boxes].findIndex(b => !b.value);
    if (nextEmpty !== -1) boxes[nextEmpty].focus();
    else boxes[5].focus();
    checkAllFilled();
  });
});

function checkAllFilled() {
  const allFilled = [...boxes].every(b => b.value.length === 1);
  verifyBtn.disabled = !allFilled;
  verifyBtn.style.opacity = allFilled ? '1' : '0.5';
}

// Shake OTP boxes on error load
<% if (errMsg != null) { %>
document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('otpBoxes').classList.add('shake');
});
<% } %>

/* ── Countdown timer (10 min) ── */
(function startTimer() {
  // Retrieve remaining time from sessionStorage so it persists across error reloads
  let remaining = parseInt(sessionStorage.getItem('otpRemaining') || '') || 600;

  const timerEl   = document.getElementById('otpTimer');
  const resendBtn = document.getElementById('resendBtn');

  function update() {
    if (!timerEl) return;
    const m = Math.floor(remaining / 60);
    const s = remaining % 60;
    timerEl.textContent = `${m}:${s.toString().padStart(2,'0')}`;
    timerEl.classList.toggle('warn', remaining <= 60);
    if (remaining <= 0) {
      timerEl.textContent = 'Expired';
      clearInterval(tick);
      if (resendBtn) resendBtn.disabled = false;
      sessionStorage.removeItem('otpRemaining');
    } else {
      remaining--;
      sessionStorage.setItem('otpRemaining', remaining);
    }
  }

  update();
  const tick = setInterval(update, 1000);

  // Enable resend after 30 s
  setTimeout(() => { if (resendBtn) resendBtn.disabled = false; }, 30000);
})();

/* ── Reset timer on resend ── */
document.getElementById('resendForm') && document.getElementById('resendForm')
  .addEventListener('submit', () => sessionStorage.setItem('otpRemaining', 600));
</script>
</body>
</html>
