package com.voting.servlet;

import com.voting.db.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

/**
 * VoteServlet – records a user's vote after all pre-conditions are satisfied.
 */
@WebServlet("/VoteServlet")
public class VoteServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        /* ── Session guard ── */
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect("login.jsp");
            return;
        }

        int userId = (int) session.getAttribute("userId");
        boolean hasVoted = (boolean) session.getAttribute("hasVoted");

        if (hasVoted) {
            resp.sendRedirect("dashboard.jsp?error=already_voted");
            return;
        }

        String candidateIdStr = req.getParameter("candidateId");
        if (candidateIdStr == null || candidateIdStr.isEmpty()) {
            resp.sendRedirect("dashboard.jsp?error=invalid_candidate");
            return;
        }

        int candidateId;
        try {
            candidateId = Integer.parseInt(candidateIdStr);
        } catch (NumberFormatException e) {
            resp.sendRedirect("dashboard.jsp?error=invalid_candidate");
            return;
        }

        /* ── Check election status ── */
        try (Connection con = DBConnection.getConnection()) {

            // 1. Verify election is OPEN
            String statusSql = "SELECT status FROM election_status WHERE id = 1";
            try (PreparedStatement ps = con.prepareStatement(statusSql);
                 ResultSet rs = ps.executeQuery()) {
                if (!rs.next() || !"OPEN".equals(rs.getString("status"))) {
                    resp.sendRedirect("dashboard.jsp?error=election_closed");
                    return;
                }
            }

            // 2. Double-check has_voted in DB (prevent race condition)
            String checkSql = "SELECT has_voted FROM users WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(checkSql)) {
                ps.setInt(1, userId);
                ResultSet rs = ps.executeQuery();
                if (rs.next() && rs.getInt("has_voted") == 1) {
                    session.setAttribute("hasVoted", true);
                    resp.sendRedirect("dashboard.jsp?error=already_voted");
                    return;
                }
            }

            // 3. Record vote
            con.setAutoCommit(false);
            try {
                String insertVote = "INSERT INTO votes (user_id, candidate_id) VALUES (?, ?)";
                try (PreparedStatement ps = con.prepareStatement(insertVote)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, candidateId);
                    ps.executeUpdate();
                }

                String updateUser = "UPDATE users SET has_voted = 1 WHERE id = ?";
                try (PreparedStatement ps = con.prepareStatement(updateUser)) {
                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }

                con.commit();
                session.setAttribute("hasVoted", true);
                resp.sendRedirect("voteSuccess.jsp");

            } catch (SQLException e) {
                con.rollback();
                resp.sendRedirect("dashboard.jsp?error=vote_failed");
            } finally {
                con.setAutoCommit(true);
            }

        } catch (SQLException e) {
            resp.sendRedirect("dashboard.jsp?error=db_error");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("dashboard.jsp");
    }
}
