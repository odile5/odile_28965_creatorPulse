# CreatorPulse — Streamlit Innovation Application

This folder contains the **CreatorPulse: Social Media Content Performance Tracker** Streamlit web application built for the **INSY 8311** PL/SQL final project.

## Design & Schema Alignment
- Queries verified base tables (`CREATORS`, `PLATFORMS`, `LOCATIONS`, `POSTS`, `POST_METRICS`) directly.
- Uses only the **latest metric snapshot per post** (`CAPTURED_AT DESC, METRIC_ID DESC`) for dashboard KPIs, tables, and charts to avoid counting a post multiple times.
- Preserves missing (`NULL`) metric values rather than silently converting them to zero.
- Calculates **CreatorPulse Dashboard Engagement Rate (%)** as:
  `((Likes + Comments + Shares + Saves) / Views) * 100`
  only when `Views > 0` and Likes, Comments, Shares, and Saves are all non-null.
- Submits new metric snapshots through existing procedure `PRC_LOG_METRICS`, committing on success and rolling back on failure.

## Windows Setup (Command Prompt & PowerShell)

### 1. Navigate to the `innovation` folder
**Command Prompt (cmd):**
```cmd
cd path\to\odile_28965_creatorPulse\innovation
```
**PowerShell:**
```powershell
cd path\to\odile_28965_creatorPulse\innovation
```

### 2. Create and activate a virtual environment
**Command Prompt (cmd):**
```cmd
python -m venv .venv
.venv\Scripts\activate.bat
```
**PowerShell:**
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```
*(If PowerShell blocks script activation, run `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser` first.)*

### 3. Install dependencies
**Command Prompt (cmd) & PowerShell:**
```cmd
pip install -r requirements.txt
```

### 4. Configure Oracle credentials
Copy `.env.example` to `.env` and fill in your local password:
**Command Prompt (cmd):**
```cmd
copy .env.example .env
```
**PowerShell:**
```powershell
Copy-Item .env.example .env
```
Edit `.env`:
```env
ORACLE_USER=ODILE_ADMIN
ORACLE_PASSWORD=your_actual_local_password
ORACLE_DSN=localhost:1521/WED_28965_ODILE_CP_DB
```
Do not commit `.env` to Git.

### 5. Run the Streamlit app
**Command Prompt (cmd) & PowerShell:**
```cmd
streamlit run app.py
```

## Troubleshooting Common Oracle Connection Errors
- **ORA-12541 / TNS:no listener or connection refused:** Start the Oracle Listener and database instance/PDB (`WED_28965_ODILE_CP_DB`), and confirm port `1521` is listening on `localhost`.
- **ORA-12514 / service does not exist:** Check `lsnrctl status` or query `SELECT name, open_mode FROM v$pdbs;` in SQL Developer to confirm the service name matches `WED_28965_ODILE_CP_DB`.
- **ORA-01017 / invalid username/password:** Verify `ORACLE_USER` (`ODILE_ADMIN`) and `ORACLE_PASSWORD` in `.env` and confirm the account is not locked (`ALTER USER ODILE_ADMIN ACCOUNT UNLOCK;`).
- **Missing environment variables in app:** Ensure `.env` is in the working directory where `streamlit run app.py` is executed, or set `ORACLE_USER`, `ORACLE_PASSWORD`, and `ORACLE_DSN` directly in your shell.
