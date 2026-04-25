<!-- Banner -->
<p align="center">
  <img src="https://img.shields.io/badge/Java-11+-orange?style=for-the-badge&logo=openjdk&logoColor=white"/>
  <img src="https://img.shields.io/badge/Apache_Tomcat-9.0-yellow?style=for-the-badge&logo=apachetomcat&logoColor=white"/>
  <img src="https://img.shields.io/badge/MySQL-8.0-blue?style=for-the-badge&logo=mysql&logoColor=white"/>
  <img src="https://img.shields.io/badge/Maven-3.6+-red?style=for-the-badge&logo=apachemaven&logoColor=white"/>
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge"/>
</p>

<h1 align="center">🗳️ Online Voting System</h1>

<p align="center">
  <strong>A secure, full-stack web application for conducting online elections.</strong><br/>
  Built with Java Servlets · JSP · JDBC · MySQL · JavaMail OTP
</p>

<p align="center">
  <a href="#-features">Features</a> •
  <a href="#-tech-stack">Tech Stack</a> •
  <a href="#-database-schema">Database</a> •
  <a href="#-project-structure">Structure</a> •
  <a href="#-quick-start">Quick Start</a> •
  <a href="#-screenshots">Screenshots</a>
</p>

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔐 **Email OTP Verification** | Voters verify their email with a 6-digit OTP before registration completes |
| 🗳️ **One-Vote Guarantee** | Each voter can cast exactly one ballot — enforced at DB and session level |
| 📊 **Live Results** | Real-time vote tallies with candidate ranking |
| 🛡️ **Admin Dashboard** | Manage candidates, users, votes, and election open/close status |
| 👤 **Voter Management** | Register, login, and profile management for voters |
| 📋 **Candidate Management** | Add/edit/remove candidates with party and symbol info |
| 🔒 **Session Security** | Server-side session handling; auto-redirect if not authenticated |
| 📱 **Responsive UI** | Dark-themed, modern interface that works on all screen sizes |

---

## 🛠️ Tech Stack

<p align="center">
  <img src="https://img.shields.io/badge/Java-Servlets-orange?style=flat-square&logo=java"/>
  <img src="https://img.shields.io/badge/JSP-Views-blue?style=flat-square&logo=java"/>
  <img src="https://img.shields.io/badge/JDBC-Database-teal?style=flat-square"/>
  <img src="https://img.shields.io/badge/MySQL-8.0-4479A1?style=flat-square&logo=mysql&logoColor=white"/>
  <img src="https://img.shields.io/badge/JavaMail-SMTP-red?style=flat-square"/>
  <img src="https://img.shields.io/badge/Maven-Build-C71A36?style=flat-square&logo=apachemaven"/>
  <img src="https://img.shields.io/badge/Tomcat-9.0-F8DC75?style=flat-square&logo=apachetomcat"/>
  <img src="https://img.shields.io/badge/JSTL-1.2-9B59B6?style=flat-square"/>
</p>

| Layer | Technology |
|-------|-----------|
| **Frontend** | JSP, HTML5, CSS3, JavaScript |
| **Backend** | Java 11, Servlets (javax.servlet 4.0) |
| **Database** | MySQL 8.0 via JDBC (`mysql-connector-j 8.3.0`) |
| **Email** | JavaMail (`javax.mail 1.6.2`) via Gmail SMTP |
| **Build** | Apache Maven 3.6+, WAR packaging |
| **Server** | Apache Tomcat 9.0 |
| **Template** | JSTL 1.2 |

---

## 🗄️ Database Schema

```
votingdb
│
├── users             — Registered voters (email, voter ID, has_voted flag)
├── admin             — Admin credentials (default: admin / Admin@123)
├── candidates        — Candidate name, party, symbol, photo
├── votes             — Records who voted for whom (unique per user)
└── election_status   — OPEN / CLOSED toggle controlled by admin
```

### Entity Relationships

```
users (1) ──────────< votes (N) >────────── (1) candidates
                         │
                   unique(user_id)
                  (one vote per user)

admin ──── controls ──── election_status
```

---

## 📁 Project Structure

```
OnlineVotingSystem/
│
├── src/main/
│   ├── java/com/voting/
│   │   ├── db/
│   │   │   └── DBConnection.java          # Singleton JDBC connection
│   │   ├── servlet/
│   │   │   ├── RegisterServlet.java        # Send OTP → store in session
│   │   │   ├── VerifyOtpServlet.java       # Validate OTP → create user
│   │   │   ├── LoginServlet.java           # Voter authentication
│   │   │   ├── LogoutServlet.java          # Invalidate session
│   │   │   ├── VoteServlet.java            # Cast vote logic
│   │   │   ├── CandidateServlet.java       # Admin: add/edit/delete candidates
│   │   │   ├── ElectionServlet.java        # Admin: open/close election
│   │   │   └── AdminLoginServlet.java      # Admin authentication
│   │   └── util/
│   │       └── EmailService.java           # Gmail SMTP OTP sender
│   │
│   └── webapp/
│       ├── index.jsp                       # Landing / home page
│       ├── register.jsp                    # Voter registration form
│       ├── verify-otp.jsp                  # OTP verification page
│       ├── login.jsp                       # Voter login
│       ├── dashboard.jsp                   # Voter dashboard + vote
│       ├── result.jsp                      # Live election results
│       ├── voteSuccess.jsp                 # Vote confirmation
│       ├── adminLogin.jsp                  # Admin login
│       ├── adminDashboard.jsp              # Admin control center
│       ├── manageCandidates.jsp            # Candidate CRUD
│       ├── manageUsers.jsp                 # User management
│       ├── manageVotes.jsp                 # Vote audit log
│       ├── navbar.jsp / footer.jsp         # Shared layout
│       ├── css/                            # Stylesheets
│       ├── js/                             # JavaScript files
│       └── images/                         # Static assets
│
├── schema.sql                              # Full DB schema + seed data
├── pom.xml                                 # Maven build config
├── HOW_TO_RUN.md                           # Quick run guide
└── SETUP_GUIDE.md                          # Full setup instructions
```

---

## 🚀 Quick Start

### Prerequisites

| Tool | Version | Download |
|------|---------|----------|
| JDK | 11+ | [adoptium.net](https://adoptium.net/) |
| Apache Maven | 3.6+ | [maven.apache.org](https://maven.apache.org/download.cgi) |
| Apache Tomcat | 9.0 | [tomcat.apache.org](https://tomcat.apache.org/download-90.cgi) |
| MySQL Server | 8.0+ | [mysql.com](https://dev.mysql.com/downloads/mysql/) |

### 1 — Clone the repository

```bash
git clone https://github.com/indhiran08-coder/OnlineVotingSystem.git
cd OnlineVotingSystem
```

### 2 — Set up the database

```bash
mysql -u root -p < schema.sql
```

This creates the `votingdb` database with all tables and seeds:
- Default admin: `admin` / `Admin@123`
- 3 sample candidates

### 3 — Configure the database connection

Edit `src/main/java/com/voting/db/DBConnection.java`:

```java
private static final String URL  = "jdbc:mysql://localhost:3306/votingdb";
private static final String USER = "root";          // ← your MySQL username
private static final String PASS = "yourpassword";  // ← your MySQL password
```

### 4 — Configure Gmail OTP (optional but recommended)

Edit `src/main/java/com/voting/util/EmailService.java`:

```java
private static final String SENDER_EMAIL    = "your_email@gmail.com";
private static final String SENDER_PASSWORD = "xxxx xxxx xxxx xxxx"; // App Password
```

> **How to get an App Password:** Google Account → Security → 2-Step Verification → App Passwords

### 5 — Build the project

```bash
mvn clean package
```

The WAR file is created at `target/OnlineVotingSystem.war`.

### 6 — Deploy to Tomcat

Copy the WAR to your Tomcat `webapps/` folder:

```bash
# Windows
copy target\OnlineVotingSystem.war "C:\Program Files\Apache Software Foundation\Tomcat 9.0\webapps\"

# Linux / macOS
cp target/OnlineVotingSystem.war $CATALINA_HOME/webapps/
```

Start Tomcat, then open:

```
http://localhost:8080/OnlineVotingSystem/
```

---

## 🔑 Default Credentials

| Role | URL | Username | Password |
|------|-----|----------|----------|
| Admin | `/adminLogin.jsp` | `admin` | `Admin@123` |
| Voter | `/register.jsp` | Register with a valid email | OTP sent |

---

## 🔄 User Flows

### Voter Registration Flow

```
Register Form ──► Send OTP via Gmail ──► Verify OTP Page ──► Account Created ──► Login
```

### Voting Flow

```
Login ──► Dashboard ──► Select Candidate ──► Confirm Vote ──► Vote Success ──► Results
```

### Admin Flow

```
Admin Login ──► Dashboard ──► Manage Candidates / Users / Votes ──► Open/Close Election
```

---

## 🛡️ Security Highlights

- ✅ **OTP expires in 10 minutes** — stored only in server-side session
- ✅ **One-vote enforcement** — `UNIQUE KEY uq_user_vote(user_id)` in `votes` table
- ✅ **Session-based auth** — unauthenticated requests redirect to login
- ✅ **Admin routes protected** — separate session scope from voter routes
- ✅ **Gmail App Password** — no plain-text Gmail password stored

---

## 📄 License

This project is licensed under the **MIT License** — feel free to use, modify, and distribute.

---

<p align="center">
  Made with ❤️ by <a href="https://github.com/indhiran08-coder">indhiran08-coder</a>
</p>
