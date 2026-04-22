package com.voting.servlet;

import com.voting.db.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

/**
 * RegisterServlet – handles new voter registration (POST /RegisterServlet).
 */
@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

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

        /* ── Persist to DB ── */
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

            resp.sendRedirect("login.jsp?registered=1");

        } catch (SQLIntegrityConstraintViolationException e) {
            req.setAttribute("error", "Email or Voter ID already registered.");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("register.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("register.jsp");
    }
}
