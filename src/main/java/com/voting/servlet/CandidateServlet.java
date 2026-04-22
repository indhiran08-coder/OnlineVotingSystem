package com.voting.servlet;

import com.voting.db.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.*;
import java.io.*;
import java.nio.file.*;
import java.sql.*;

/**
 * CandidateServlet – CRUD operations for candidates (admin only).
 *
 * Actions (via POST param "action"):
 *   add    – add a new candidate
 *   edit   – update candidate details
 *   delete – remove a candidate by id
 */
@WebServlet("/CandidateServlet")
@MultipartConfig(maxFileSize = 2 * 1024 * 1024)   // 2 MB
public class CandidateServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        /* ── Admin guard ── */
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            resp.sendRedirect("adminLogin.jsp");
            return;
        }

        String action = req.getParameter("action");

        switch (action == null ? "" : action) {
            case "add":    addCandidate   (req, resp); break;
            case "edit":   editCandidate  (req, resp); break;
            case "delete": deleteCandidate(req, resp); break;
            default:       resp.sendRedirect("manageCandidates.jsp");
        }
    }

    /* ── Add ── */
    private void addCandidate(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String name   = req.getParameter("name").trim();
        String party  = req.getParameter("party").trim();
        String symbol = req.getParameter("symbol").trim();
        String photo  = handleUpload(req);

        String sql = "INSERT INTO candidates (name, party, symbol, photo) VALUES (?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, party);
            ps.setString(3, symbol);
            ps.setString(4, photo);
            ps.executeUpdate();
            resp.sendRedirect("manageCandidates.jsp?msg=added");
        } catch (SQLException e) {
            resp.sendRedirect("manageCandidates.jsp?error=" + encode(e.getMessage()));
        }
    }

    /* ── Edit ── */
    private void editCandidate(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int    id     = Integer.parseInt(req.getParameter("id"));
        String name   = req.getParameter("name").trim();
        String party  = req.getParameter("party").trim();
        String symbol = req.getParameter("symbol").trim();
        String photo  = handleUpload(req);

        // If no new photo uploaded keep existing
        String sql;
        if ("default.png".equals(photo)) {
            sql = "UPDATE candidates SET name=?, party=?, symbol=? WHERE id=?";
        } else {
            sql = "UPDATE candidates SET name=?, party=?, symbol=?, photo=? WHERE id=?";
        }

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, party);
            ps.setString(3, symbol);
            if ("default.png".equals(photo)) {
                ps.setInt(4, id);
            } else {
                ps.setString(4, photo);
                ps.setInt   (5, id);
            }
            ps.executeUpdate();
            resp.sendRedirect("manageCandidates.jsp?msg=updated");
        } catch (SQLException e) {
            resp.sendRedirect("manageCandidates.jsp?error=" + encode(e.getMessage()));
        }
    }

    /* ── Delete ── */
    private void deleteCandidate(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int id = Integer.parseInt(req.getParameter("id"));
        String sql = "DELETE FROM candidates WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
            resp.sendRedirect("manageCandidates.jsp?msg=deleted");
        } catch (SQLException e) {
            resp.sendRedirect("manageCandidates.jsp?error=" + encode(e.getMessage()));
        }
    }

    /* ── Photo upload helper ── */
    private String handleUpload(HttpServletRequest req) throws IOException, ServletException {
        Part photoPart = req.getPart("photo");
        if (photoPart == null || photoPart.getSize() == 0) return "default.png";

        String original = Paths.get(photoPart.getSubmittedFileName()).getFileName().toString();
        String ext = original.contains(".") ? original.substring(original.lastIndexOf('.')) : ".jpg";
        String filename = "candidate_" + System.currentTimeMillis() + ext;

        String uploadDir = getServletContext().getRealPath("/images/candidates/");
        Files.createDirectories(Paths.get(uploadDir));
        photoPart.write(uploadDir + File.separator + filename);
        return filename;
    }

    private String encode(String s) {
        try { return java.net.URLEncoder.encode(s, "UTF-8"); }
        catch (Exception e) { return "error"; }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("manageCandidates.jsp");
    }
}
