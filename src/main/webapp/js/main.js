/* ============================================================
   main.js – Online Voting System
   ============================================================ */

/* ── Animated counters ── */
function animateCounter(el) {
  const target = parseInt(el.dataset.target, 10) || 0;
  const duration = 1400;
  const step = target / (duration / 16);
  let current = 0;
  const timer = setInterval(() => {
    current += step;
    if (current >= target) { current = target; clearInterval(timer); }
    el.textContent = Math.floor(current).toLocaleString();
  }, 16);
}

document.addEventListener('DOMContentLoaded', () => {
  /* ── Run counters when visible ── */
  const counters = document.querySelectorAll('[data-target]');
  if ('IntersectionObserver' in window) {
    const obs = new IntersectionObserver(entries => {
      entries.forEach(e => { if (e.isIntersecting) { animateCounter(e.target); obs.unobserve(e.target); } });
    }, { threshold: 0.5 });
    counters.forEach(c => obs.observe(c));
  } else {
    counters.forEach(animateCounter);
  }

  /* ── Progress bars (results page) ── */
  document.querySelectorAll('.progress-fill').forEach(bar => {
    const w = bar.dataset.width || '0';
    setTimeout(() => { bar.style.width = w + '%'; }, 300);
  });

  /* ── Auto-dismiss alerts ── */
  document.querySelectorAll('.auto-dismiss').forEach(alert => {
    setTimeout(() => {
      alert.style.transition = 'opacity .5s';
      alert.style.opacity = '0';
      setTimeout(() => alert.remove(), 500);
    }, 4000);
  });

  /* ── Password strength indicator ── */
  const pwdInput = document.getElementById('password');
  const pwdBar   = document.getElementById('pwdStrengthBar');
  if (pwdInput && pwdBar) {
    pwdInput.addEventListener('input', () => {
      const val = pwdInput.value;
      let score = 0;
      if (val.length >= 6)  score++;
      if (val.length >= 10) score++;
      if (/[A-Z]/.test(val)) score++;
      if (/[0-9]/.test(val)) score++;
      if (/[^A-Za-z0-9]/.test(val)) score++;
      const colors = ['#ef233c','#f77f00','#f9c74f','#90be6d','#06d6a0'];
      const widths  = [20,40,60,80,100];
      pwdBar.style.width = widths[score-1]+'%' || '0%';
      pwdBar.style.background = colors[score-1] || '#ef233c';
    });
  }

  /* ── Vote confirmation modal ── */
  document.querySelectorAll('.vote-form').forEach(form => {
    form.addEventListener('submit', function(e) {
      e.preventDefault();
      const candidate = this.dataset.candidate;
      if (confirm(`✔  Confirm your vote for ${candidate}?\n\nThis action cannot be undone.`)) {
        this.submit();
      }
    });
  });

  /* ── Admin table search ── */
  const searchInput = document.getElementById('tableSearch');
  if (searchInput) {
    searchInput.addEventListener('input', function() {
      const q = this.value.toLowerCase();
      document.querySelectorAll('.searchable-row').forEach(row => {
        row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
      });
    });
  }

  /* ── Confetti (vote success page) ── */
  const confettiCanvas = document.getElementById('confettiCanvas');
  if (confettiCanvas) launchConfetti(confettiCanvas);

  /* ── Sidebar active link ── */
  const currentHref = window.location.pathname.split('/').pop();
  document.querySelectorAll('.sidebar-nav a').forEach(link => {
    if (link.getAttribute('href') === currentHref) link.classList.add('active');
  });
});

/* ── Confetti helper ── */
function launchConfetti(canvas) {
  const ctx = canvas.getContext('2d');
  canvas.width  = window.innerWidth;
  canvas.height = window.innerHeight;
  const pieces = Array.from({length: 120}, () => ({
    x: Math.random() * canvas.width,
    y: Math.random() * -canvas.height,
    w: 8 + Math.random() * 8,
    h: 6 + Math.random() * 6,
    r: Math.random() * Math.PI * 2,
    dr: (Math.random() - .5) * .1,
    dy: 2 + Math.random() * 3,
    color: ['#4361ee','#f9c74f','#06d6a0','#ef233c','#7b2ff7'][Math.floor(Math.random()*5)]
  }));
  let frame;
  function draw() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    pieces.forEach(p => {
      ctx.save();
      ctx.translate(p.x + p.w/2, p.y + p.h/2);
      ctx.rotate(p.r);
      ctx.fillStyle = p.color;
      ctx.fillRect(-p.w/2, -p.h/2, p.w, p.h);
      ctx.restore();
      p.y += p.dy; p.r += p.dr;
      if (p.y > canvas.height) { p.y = -20; p.x = Math.random() * canvas.width; }
    });
    frame = requestAnimationFrame(draw);
  }
  draw();
  setTimeout(() => { cancelAnimationFrame(frame); ctx.clearRect(0,0,canvas.width,canvas.height); }, 5000);
}

/* ── Results pie chart ── */
function renderPieChart(canvasId, labels, values, colors) {
  const canvas = document.getElementById(canvasId);
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  const total = values.reduce((a, b) => a + b, 0) || 1;
  let start = -Math.PI / 2;
  const cx = canvas.width / 2, cy = canvas.height / 2, r = Math.min(cx, cy) - 20;
  values.forEach((val, i) => {
    const angle = (val / total) * 2 * Math.PI;
    ctx.beginPath();
    ctx.moveTo(cx, cy);
    ctx.arc(cx, cy, r, start, start + angle);
    ctx.closePath();
    ctx.fillStyle = colors[i];
    ctx.fill();
    // Label
    const midAngle = start + angle / 2;
    const lx = cx + (r * 0.65) * Math.cos(midAngle);
    const ly = cy + (r * 0.65) * Math.sin(midAngle);
    if (val > 0) {
      ctx.fillStyle = '#fff';
      ctx.font = 'bold 13px Inter, sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText(Math.round((val / total) * 100) + '%', lx, ly);
    }
    start += angle;
  });
}
