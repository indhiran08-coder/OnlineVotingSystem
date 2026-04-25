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
 * RegisterServlet – validates registration form, sends an OTP email,
 * then redirects to the OTP verification page.
 * The user record is NOT inserted until OTP is verified.
 */
@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String name     = req.getParameter("name").trim();
        String email    = req.getParameter("email").trim().toLowerCase();
        String password = req.getParameter("password");
        String confirm  = req.getParameter("confirm_password");
        String ageStr   = req.getParameter("age");
        String voterId  = req.getParameter("voter_id").trim().toUpperCase();
        String gender   = req.getParameter("gender");

        /* ── Server-side validation ── */
        if (name.isEmpty() || email.isEmpty() || password.isEmpty()
                || ageStr.isEmpty() || voterId.isEmpty() || gender == null) {
            req.setAttribute("error", "All fields are required.");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        int age;
        try {
            age = Integer.parseInt(ageStr);
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Invalid age.");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        if (age < 18) {
            req.setAttribute("error", "You must be at least 18 years old to register.");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        if (!password.equals(confirm)) {
            req.setAttribute("error", "Passwords do not match.");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        if (password.length() < 6) {
            req.setAttribute("error", "Password must be at least 6 characters.");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        /* ── Check for existing email / voter_id before sending OTP ── */
        String checkSql = "SELECT id FROM users WHERE email=? OR voter_id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(checkSql)) {
            ps.setString(1, email);
            ps.setString(2, voterId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                req.setAttribute("error", "Email or Voter ID is already registered.");
                req.getRequestDispatcher("register.jsp").forward(req, resp);
                return;
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        /* ── Generate 6-digit OTP ── */
        String otp = String.format("%06d", RANDOM.nextInt(1_000_000));

        /* ── Send OTP email ── */
        try {
            EmailService.sendOtp(email, otp);
        } catch (Exception e) {
            req.setAttribute("error",
                "Could not send verification email. Please check your email address and try again. ("
                + e.getMessage() + ")");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        /* ── Store pending registration + OTP in session ── */
        HttpSession session = req.getSession(true);
        session.setAttribute("pending_name",     name);
        session.setAttribute("pending_email",    email);
        session.setAttribute("pending_password", password);
        session.setAttribute("pending_age",      age);
        session.setAttribute("pending_voter_id", voterId);
        session.setAttribute("pending_gender",   gender);
        session.setAttribute("otp_code",         otp);
        session.setAttribute("otp_expiry",       System.currentTimeMillis() + 10 * 60 * 1000L); // 10 min
        session.setAttribute("otp_attempts",     0);

        resp.sendRedirect("VerifyOtpServlet");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("register.jsp");
    }
}
