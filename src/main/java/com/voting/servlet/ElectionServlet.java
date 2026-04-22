package com.voting.servlet;

import com.voting.db.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

/**
 * ElectionServlet – admin controls for election lifecycle.
 *
 * Actions (GET param "action"):
 *   open    – set election status = OPEN
 *   close   – set election status = CLOSED
 *   reset   – close election AND clear all votes / has_voted flags
 *   deleteUser – delete a user by id
 */
@WebServlet("/ElectionServlet")
public class ElectionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        /* ── Admin guard ── */
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            resp.sendRedirect("adminLogin.jsp");
            return;
        }

        String action = req.getParameter("action");

        switch (action == null ? "" : action) {
            case "open":       setStatus(resp, "OPEN");  break;
            case "close":      setStatus(resp, "CLOSED"); break;
            case "reset":      resetElection(resp);       break;
            case "deleteUser": deleteUser(req, resp);     break;
            default:           resp.sendRedirect("adminDashboard.jsp");
        }
    }

    private void setStatus(HttpServletResponse resp, String status) throws IOException {
        String sql = "UPDATE election_status SET status = ? WHERE id = 1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.executeUpdate();
            resp.sendRedirect("adminDashboard.jsp?msg=status_" + status.toLowerCase());
        } catch (SQLException e) {
            resp.sendRedirect("adminDashboard.jsp?error=" + e.getMessage());
        }
    }

    private void resetElection(HttpServletResponse resp) throws IOException {
        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try {
                con.prepareStatement("DELETE FROM votes").executeUpdate();
                con.prepareStatement("UPDATE users SET has_voted = 0").executeUpdate();
                con.prepareStatement("UPDATE election_status SET status = 'CLOSED' WHERE id = 1").executeUpdate();
                con.commit();
                resp.sendRedirect("adminDashboard.jsp?msg=reset");
            } catch (SQLException e) {
                con.rollback();
                resp.sendRedirect("adminDashboard.jsp?error=" + e.getMessage());
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            resp.sendRedirect("adminDashboard.jsp?error=" + e.getMessage());
        }
    }

    private void deleteUser(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        String sql = "DELETE FROM users WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
            resp.sendRedirect("manageUsers.jsp?msg=deleted");
        } catch (SQLException e) {
            resp.sendRedirect("manageUsers.jsp?error=" + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}
