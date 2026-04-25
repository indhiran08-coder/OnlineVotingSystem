package com.voting.util;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.Properties;

/**
 * EmailService – sends OTP verification emails via Gmail SMTP.
 *
 * ╔══════════════════════════════════════════════════════════╗
 * ║ CONFIGURE YOUR GMAIL CREDENTIALS BELOW ║
 * ║ 1. Use a Gmail address as SENDER_EMAIL ║
 * ║ 2. For SENDER_PASSWORD, generate a 16-char ║
 * ║ "App Password" from: ║
 * ║ Google Account → Security → App Passwords ║
 * ║ (2-Step Verification must be enabled first) ║
 * ╚══════════════════════════════════════════════════════════╝
 */
public class EmailService {

    // ─── ✏️ FILL IN YOUR GMAIL DETAILS HERE ───────────────────
    private static final String SENDER_EMAIL = "kingindhiran08@gmail.com"; // ← change
    private static final String SENDER_PASSWORD = "yecg vnox uvbo ucev"; // ← App Password
    // ────────────────────────────────────────────────────────────

    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final int SMTP_PORT = 587;

    /**
     * Sends a 6-digit OTP email to the given recipient address.
     *
     * @param recipientEmail the voter's email address entered in the form
     * @param otp            the 6-digit code to embed in the email
     * @throws MessagingException if the email cannot be sent
     */
    public static void sendOtp(String recipientEmail, String otp) throws MessagingException {

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", String.valueOf(SMTP_PORT));
        props.put("mail.smtp.ssl.trust", SMTP_HOST);

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, SENDER_PASSWORD);
            }
        });

        Message message = new MimeMessage(session);
        message.setFrom(new InternetAddress(SENDER_EMAIL));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipientEmail));
        message.setSubject("Your VoteSystem Verification Code");

        // ── HTML email body ──────────────────────────────────────
        String htmlBody = "<!DOCTYPE html>" +
                "<html><body style='margin:0;padding:0;background:#0f172a;font-family:Arial,sans-serif'>" +
                "<table width='100%' cellpadding='0' cellspacing='0'>" +
                "<tr><td align='center' style='padding:40px 0'>" +
                "<table width='480' cellpadding='0' cellspacing='0' " +
                "style='background:#1e293b;border-radius:16px;overflow:hidden;" +
                "box-shadow:0 8px 32px rgba(0,0,0,.4)'>" +

                // header
                "<tr><td style='background:linear-gradient(135deg,#7c3aed,#4f46e5);" +
                "padding:32px 40px;text-align:center'>" +
                "<h1 style='color:#fff;margin:0;font-size:24px'>🗳️ VoteSystem</h1>" +
                "<p style='color:rgba(255,255,255,.8);margin:8px 0 0'>Email Verification</p>" +
                "</td></tr>" +

                // body
                "<tr><td style='padding:40px'>" +
                "<p style='color:#cbd5e1;font-size:15px;margin:0 0 24px'>Hello,</p>" +
                "<p style='color:#cbd5e1;font-size:15px;margin:0 0 32px'>" +
                "Use the one-time password below to complete your voter registration. " +
                "This code is valid for <strong style='color:#a78bfa'>10 minutes</strong>." +
                "</p>" +

                // OTP box
                "<div style='background:#0f172a;border:2px solid #4f46e5;border-radius:12px;" +
                "padding:28px;text-align:center;margin-bottom:32px'>" +
                "<p style='color:#94a3b8;font-size:12px;letter-spacing:2px;text-transform:uppercase;" +
                "margin:0 0 12px'>Your OTP Code</p>" +
                "<span style='color:#a78bfa;font-size:42px;font-weight:700;letter-spacing:12px'>" +
                otp + "</span>" +
                "</div>" +

                "<p style='color:#64748b;font-size:13px;margin:0'>" +
                "If you did not request this, please ignore this email." +
                "</p>" +
                "</td></tr>" +

                // footer
                "<tr><td style='background:#0f172a;padding:20px 40px;text-align:center'>" +
                "<p style='color:#475569;font-size:12px;margin:0'>" +
                "© 2026 VoteSystem. This is an automated message – please do not reply." +
                "</p>" +
                "</td></tr>" +

                "</table></td></tr></table>" +
                "</body></html>";

        message.setContent(htmlBody, "text/html; charset=UTF-8");
        Transport.send(message);
    }
}
