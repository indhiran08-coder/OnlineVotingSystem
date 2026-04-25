package com.voting.servlet;

import com.voting.db.DBConnection;
import com.voting.util.EmailService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.security.SecureRandom;
import java.sql.*;

/**
 * VerifyOtpServlet – validates the OTP entered by the user.
 *
 * GET  /VerifyOtpServlet  → shows verify-otp.jsp
 * POST /VerifyOtpServlet  → checks OTP:
 *   ✓ correct & not expired → INSERT user → redirect to login.jsp?registered=1
 *   ✗ wrong               → back to verify-otp.jsp with error
 *   ✗ expired             → back to verify-otp.jsp with expiry message
 */
@WebServlet("/VerifyOtpServlet")
public class VerifyOtpServlet extends HttpServlet {

    private static final int MAX_ATTEMPTS = 5;
    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        // If no pending registration in session, send back to register page
        if (session == null || session.getAttribute("otp_code") == null) {
            resp.sendRedirect("register.jsp");
            return;
        }
        req.getRequestDispatcher("verify-otp.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        /* ── Guard: session / OTP must exist ── */
        if (session == null || session.getAttribute("otp_code") == null) {
            resp.sendRedirect("register.jsp");
            return;
        }

        String action = req.getParameter("action");

        /* ── Resend OTP ── */
        if ("resend".equals(action)) {
            handleResend(req, resp, session);
            return;
        }

        /* ── Collect the OTP digits ── */
        String[] digits = req.getParameterValues("otp_digit");
        String enteredOtp = "";
        if (digits != null) {
            StringBuilder sb = new StringBuilder();
            for (String d : digits) {
                if (d != null) sb.append(d.trim());
            }
            enteredOtp = sb.toString();
        }

        /* ── If individual digits not sent, fall back to plain field ── */
        if (enteredOtp.isEmpty()) {
            String plain = req.getParameter("otp");
            if (plain != null) enteredOtp = plain.trim();
        }

        String storedOtp    = (String)  session.getAttribute("otp_code");
        long   expiry       = (long)    session.getAttribute("otp_expiry");
        int    attempts     = (int)     session.getAttribute("otp_attempts");

        /* ── Expiry check ── */
        if (System.currentTimeMillis() > expiry) {
            req.setAttribute("error", "Your OTP has expired. Please request a new one.");
            req.setAttribute("expired", true);
            req.getRequestDispatcher("verify-otp.jsp").forward(req, resp);
            return;
        }

        /* ── Too many attempts ── */
        if (attempts >= MAX_ATTEMPTS) {
            req.setAttribute("error", "Too many incorrect attempts. Please register again.");
            session.invalidate();
            req.getRequestDispatcher("verify-otp.jsp").forward(req, resp);
            return;
        }

        /* ── OTP match ── */
        if (storedOtp.equals(enteredOtp)) {
            insertUserAndRedirect(req, resp, session);
        } else {
            session.setAttribute("otp_attempts", attempts + 1);
            int remaining = MAX_ATTEMPTS - (attempts + 1);
            req.setAttribute("error",
                "Incorrect OTP. " + (remaining > 0 ? remaining + " attempt(s) remaining." : "No attempts left."));
            req.getRequestDispatcher("verify-otp.jsp").forward(req, resp);
        }
    }

    /* ── Resend OTP helper ── */
    private void handleResend(HttpServletRequest req, HttpServletResponse resp,
                               HttpSession session) throws ServletException, IOException {
        String email = (String) session.getAttribute("pending_email");
        String newOtp = String.format("%06d", RANDOM.nextInt(1_000_000));
        try {
            EmailService.sendOtp(email, newOtp);
            session.setAttribute("otp_code",     newOtp);
            session.setAttribute("otp_expiry",   System.currentTimeMillis() + 10 * 60 * 1000L);
            session.setAttribute("otp_attempts", 0);
            req.setAttribute("success", "A new OTP has been sent to your email.");
        } catch (Exception e) {
            req.setAttribute("error", "Failed to resend OTP: " + e.getMessage());
        }
        req.getRequestDispatcher("verify-otp.jsp").forward(req, resp);
    }

    /* ── Insert user and redirect ── */
    private void insertUserAndRedirect(HttpServletRequest req, HttpServletResponse resp,
                                        HttpSession session) throws ServletException, IOException {

        String name     = (String) session.getAttribute("pending_name");
        String email    = (String) session.getAttribute("pending_email");
        String password = (String) session.getAttribute("pending_password");
        int    age      = (int)    session.getAttribute("pending_age");
        String voterId  = (String) session.getAttribute("pending_voter_id");
        String gender   = (String) session.getAttribute("pending_gender");

        String sql = "INSERT INTO users (name, email, password, age, voter_id, gender) VALUES (?,?,?,?,?,?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);   // NOTE: hash passwords in production!
            ps.setInt   (4, age);
            ps.setString(5, voterId);
            ps.setString(6, gender);
            ps.executeUpdate();

            /* Clear all pending registration data from session */
            session.removeAttribute("pending_name");
            session.removeAttribute("pending_email");
            session.removeAttribute("pending_password");
            session.removeAttribute("pending_age");
            session.removeAttribute("pending_voter_id");
            session.removeAttribute("pending_gender");
            session.removeAttribute("otp_code");
            session.removeAttribute("otp_expiry");
            session.removeAttribute("otp_attempts");

            resp.sendRedirect("login.jsp?registered=1");

        } catch (SQLIntegrityConstraintViolationException e) {
            req.setAttribute("error", "Email or Voter ID is already registered.");
            req.getRequestDispatcher("verify-otp.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("verify-otp.jsp").forward(req, resp);
        }
    }
}
