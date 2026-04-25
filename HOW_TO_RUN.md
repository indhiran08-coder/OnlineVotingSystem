# 🗳️ How to Run Online Voting System After Restart

## ✅ Every Time You Want to Run the Project

---

## Step 1 — Start MySQL

Open **CMD as Administrator**:
- Press `Windows + S` → type `cmd` → Right-click → **Run as administrator**

Run:
```
net start MySQL80
```

You should see:
```
The MySQL80 service is starting.
The MySQL80 service was started successfully.
```

---

## Step 2 — Start Tomcat

Open **File Explorer** and go to:
```
C:\Program Files\Apache Software Foundation\Tomcat 9.0\bin\
```

Right-click **`startup.bat`** → **Run as administrator**

A black CMD window will open and stay open — that's normal, **don't close it!**

---

## Step 3 — Open the App in Browser

Wait 10 seconds, then open your browser and go to:

```
http://localhost:8080/OnlineVotingSystem/
```

---

## 🔐 Login Credentials

| Role  | URL | Username | Password |
|-------|-----|----------|----------|
| Admin | http://localhost:8080/OnlineVotingSystem/adminLogin.jsp | `admin` | `Admin@123` |
| Voter | http://localhost:8080/OnlineVotingSystem/register.jsp | (register first) | — |

---

## ⏹️ To Stop the Project When Done

### Stop Tomcat:
Go to:
```
C:\Program Files\Apache Software Foundation\Tomcat 9.0\bin\
```
Right-click **`shutdown.bat`** → **Run as administrator**

### Stop MySQL (optional):
In Admin CMD:
```
net stop MySQL80
```

---

## 🛠️ If Something Goes Wrong

| Problem | Solution |
|---------|----------|
| `http://localhost:8080` not opening | Tomcat is not started — run `startup.bat` as admin |
| `net start MySQL80` fails | Already running — skip this step |
| Page shows error / blank | Wait 15 more seconds and refresh the browser |
| Can't login as admin | Use exactly: `admin` / `Admin@123` |
| Port 8080 already in use | Restart PC and try again |

---

## 📁 Important Paths

| Item | Path |
|------|------|
| Project folder | `C:\Users\HP\OneDrive\Desktop\OnlineVotingSystem` |
| Tomcat bin folder | `C:\Program Files\Apache Software Foundation\Tomcat 9.0\bin` |
| MySQL bin folder | `C:\Program Files\MySQL\MySQL Server 8.0\bin` |
| WAR file | `C:\Users\HP\OneDrive\Desktop\OnlineVotingSystem\target\OnlineVotingSystem.war` |

---

## 🔄 If You Change Code and Want to Redeploy

Open PowerShell as Administrator and run these commands one by one:

```powershell
# 1. Build the project
cd "C:\Users\HP\OneDrive\Desktop\OnlineVotingSystem"
mvn package

# 2. Copy WAR to Tomcat
copy "target\OnlineVotingSystem.war" "C:\Program Files\Apache Software Foundation\Tomcat 9.0\webapps\"
```

Then refresh the browser after 10 seconds.

---

*That's it! Just 3 steps every time: Start MySQL → Start Tomcat → Open Browser* 🚀
