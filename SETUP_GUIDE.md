# Online Voting System – Complete Setup & Deployment Guide

> **Stack**: JSP · Servlet · JDBC · MySQL · Bootstrap 5 · Apache Tomcat 10  
> **Author**: Antigravity  
> **Date**: 2025

---

## 📁 Project Structure

```
OnlineVotingSystem/
├── pom.xml                                  ← Maven build file
├── schema.sql                               ← Database schema
├── SETUP_GUIDE.md                           ← This file
│
└── src/main/
    ├── java/com/voting/
    │   ├── db/
    │   │   └── DBConnection.java            ← JDBC utility
    │   └── servlet/
    │       ├── RegisterServlet.java
    │       ├── LoginServlet.java
    │       ├── VoteServlet.java
    │       ├── LogoutServlet.java
    │       ├── AdminLoginServlet.java
    │       ├── CandidateServlet.java
    │       └── ElectionServlet.java
    │
    └── webapp/
        ├── WEB-INF/
        │   └── web.xml
        ├── css/
        │   └── style.css
        ├── js/
        │   └── main.js
        ├── images/
        │   └── candidates/                  ← Uploaded photos saved here
        │
        ├── index.jsp           ← Landing / Home page
        ├── login.jsp           ← Voter login
        ├── register.jsp        ← Voter registration
        ├── adminLogin.jsp      ← Admin login
        ├── dashboard.jsp       ← Voter dashboard (voting page)
        ├── result.jsp          ← Election results + charts
        ├── voteSuccess.jsp     ← Vote confirmation with confetti
        ├── adminDashboard.jsp  ← Admin overview + stats
        ├── manageCandidates.jsp← Add / Edit / Delete candidates
        ├── manageUsers.jsp     ← View / Search / Delete users
        ├── manageVotes.jsp     ← Vote audit log
        ├── navbar.jsp          ← Shared navigation bar
        └── footer.jsp          ← Shared footer
```

---

## 🔧 Prerequisites

| Tool | Version |
|------|---------|
| JDK | 11 or higher |
| Apache Maven | 3.8+ |
| Apache Tomcat | 9 or 10 |
| MySQL | 8.0+ |
| IDE | IntelliJ IDEA / Eclipse / VS Code |

---

## 🗄️ Step 1 – Set Up the Database

1. **Open MySQL** (MySQL Workbench, DBeaver, or terminal).
2. **Run the schema file**:

```sql
SOURCE /path/to/OnlineVotingSystem/schema.sql;
-- or copy-paste its contents into your SQL editor
```

This creates:
- `votingdb` database
- `users`, `admin`, `candidates`, `votes`, `election_status` tables
- Default admin account: `admin` / `Admin@123`
- Three sample candidates

---

## ⚙️ Step 2 – Configure Database Connection

Open `src/main/java/com/voting/db/DBConnection.java` and update:

```java
private static final String DB_URL  = "jdbc:mysql://localhost:3306/votingdb?useSSL=false&serverTimezone=UTC";
private static final String DB_USER = "root";       // ← your MySQL username
private static final String DB_PASS = "root";       // ← your MySQL password
```

---

## 🏗️ Step 3 – Build the Project

In the project root directory (where `pom.xml` is):

```bash
mvn clean package
```

This generates:

```
target/OnlineVotingSystem.war
```

---

## 🚀 Step 4 – Deploy to Tomcat

### Option A – Copy WAR manually
1. Copy `target/OnlineVotingSystem.war` to `<TOMCAT_HOME>/webapps/`
2. Start Tomcat: `<TOMCAT_HOME>/bin/startup.bat` (Windows) or `startup.sh` (Unix)
3. Tomcat auto-deploys the WAR

### Option B – Maven Tomcat Plugin (development)
Add to `pom.xml` and run:
```bash
mvn tomcat7:run
```

### Option C – IDE (IntelliJ IDEA)
1. `File → Project Structure → Artifacts → + → Web Application: Archive`
2. Add Tomcat local server in `Run → Edit Configurations`
3. Deploy the artifact and click ▶️ Run

---

## 🌐 Step 5 – Access the Application

Open your browser:

```
http://localhost:8080/OnlineVotingSystem/
```

| Page | URL |
|------|-----|
| Home | `/index.jsp` |
| Register | `/register.jsp` |
| Voter Login | `/login.jsp` |
| Admin Login | `/adminLogin.jsp` |
| Results | `/result.jsp` |

---

## 🔐 Default Credentials

| Role | Username | Password |
|------|----------|----------|
| **Admin** | `admin` | `Admin@123` |
| **Voter** | (register first) | — |

---

## 🗓️ Usage Workflow

### Voter Flow
1. Go to `/register.jsp` → fill form → submit
2. Login at `/login.jsp`
3. View candidates on `/dashboard.jsp`
4. Click **Vote** button (only when election is OPEN)
5. See confirmation at `/voteSuccess.jsp`
6. Check live results at `/result.jsp`

### Admin Flow
1. Login at `/adminLogin.jsp` with `admin / Admin@123`
2. **Manage Candidates**: Add candidates with name, party, symbol, photo
3. **Start Election**: Admin Dashboard → Click "Start Election"
4. **Monitor**: See real-time vote counts on Results page
5. **Close Election**: Admin Dashboard → "Close Election"
6. **Reset** (if needed): Click "Reset All" to clear all votes

---

## 📋 Database Tables Reference

### `users`
| Column | Type | Description |
|--------|------|-------------|
| id | INT AUTO_INCREMENT PK | |
| name | VARCHAR(120) | Full name |
| email | VARCHAR(180) UNIQUE | Login email |
| password | VARCHAR(255) | Plain text (hash in production!) |
| age | INT | Must be 18+ |
| voter_id | VARCHAR(60) UNIQUE | National voter ID |
| gender | ENUM | Male/Female/Other |
| has_voted | TINYINT(1) | 0=not voted, 1=voted |

### `admin`
| Column | Type |
|--------|------|
| id | INT PK |
| username | VARCHAR(80) UNIQUE |
| password | VARCHAR(255) |

### `candidates`
| Column | Type |
|--------|------|
| id | INT PK |
| name | VARCHAR(120) |
| party | VARCHAR(120) |
| symbol | VARCHAR(120) |
| photo | VARCHAR(255) |

### `votes`
| Column | Type |
|--------|------|
| id | INT PK |
| user_id | FK → users.id |
| candidate_id | FK → candidates.id |
| voted_at | DATETIME |

### `election_status`
| Column | Type |
|--------|------|
| id | INT PK |
| status | ENUM('OPEN','CLOSED') |

---

## 🔒 Security Features

- ✅ **PreparedStatement** used in all SQL queries (no SQL injection)
- ✅ **Session guards** on every protected page (dashboard, admin pages)
- ✅ **One-vote enforcement** via DB unique constraint + session check
- ✅ **Transaction** used in VoteServlet to prevent race conditions
- ✅ **Input validation** on both client (JavaScript) and server (Servlet)
- ✅ **Admin/User session separation** via different session attribute keys

> ⚠️ **Production Note**: Passwords are stored in plain text for simplicity.  
> In production, use **BCrypt** (`org.mindrot:jbcrypt`) to hash passwords.

---

## 🎨 UI Features

- Glassmorphism cards
- Gradient buttons with hover lift effects
- Animated stat counters (admin dashboard)
- Animated progress bars (results page)
- Canvas-based pie chart (results page)
- Confetti animation (vote success page)
- Floating emoji hero graphic
- Sticky glassmorphism navbar
- Admin sidebar navigation
- Mobile-responsive layout (Bootstrap 5)
- Password strength meter
- Auto-dismiss alert messages
- Vote confirmation modal

---

## 🛠️ Troubleshooting

| Problem | Solution |
|---------|----------|
| `ClassNotFoundException: com.mysql.cj.jdbc.Driver` | Add `mysql-connector-j-8.x.x.jar` to `WEB-INF/lib/` |
| Cannot connect to database | Check `DB_URL`, `DB_USER`, `DB_PASS` in `DBConnection.java` |
| 404 on servlets | Check `@WebServlet` annotations match form `action` attributes |
| Photos not showing | Confirm `images/candidates/` folder exists in deployed webapp |
| Session expires quickly | Increase timeout in `web.xml` `<session-timeout>` |
| Port 8080 in use | Change Tomcat port in `conf/server.xml` |

---

## 📦 Dependencies (auto-downloaded by Maven)

| Library | Version | Purpose |
|---------|---------|---------|
| `javax.servlet-api` | 4.0.1 | Servlet API |
| `javax.servlet.jsp-api` | 2.3.3 | JSP API |
| `jstl` | 1.2 | JSP tag library |
| `mysql-connector-j` | 8.3.0 | MySQL JDBC driver |

**CDN (loaded from internet)**:
- Bootstrap 5.3.2
- Bootstrap Icons 1.11.3
- Google Fonts – Inter

---

*Built with ❤️ using JSP · Servlet · JDBC · MySQL · Bootstrap*
