# SiteLedger — XORVYNN

**Construction Project Documentation & Review Workspace**

SiteLedger is a construction project review application designed to organize source documents, project records, BOQ information, progress data and evidence-based audit findings.

The application uses a React frontend, Flask backend, Supabase Authentication and PostgreSQL database.

The default application does not load sample projects, synthetic training data, demo sessions or automatically generated demo findings.

---

## 1. Technology Stack

| Component | Technology |
|---|---|
| Frontend | React 19 |
| Frontend Build Tool | Vite |
| Frontend Language | JavaScript |
| Backend | Python |
| Backend Framework | Flask |
| Authentication | Supabase Auth |
| Database | PostgreSQL |
| Database Provider | Supabase |
| Document Processing | Python-based document processing |
| API Communication | HTTP / REST API |

## 2. Project Structure

```text
SiteLedger_Final_Project/
│
├── SiteLedger_AI_Frontend/
│   ├── src/
│   ├── public/
│   ├── package.json
│   ├── package-lock.json
│   └── vite.config.js
│
├── SiteLedger_AI_Backend/
│   ├── app.py
│   ├── sql/
│   │   └── 01_supabase_schema.sql
│   ├── requirements.txt
│   ├── .env.example
│   ├── .env.supabase.example
│   └── .env
│
└── README.md
```

*Note: This is a simplified project structure. Other source files and configuration files are maintained inside their respective folders.*

---

## 3. Prerequisites

Install the following software before running the application:

- Python 3.12 (64-bit)
- Node.js and npm
- Supabase account
- Git (optional)

Verify your installations:

```powershell
python --version
node --version
npm --version
```

---

## 4. Supabase Configuration

SiteLedger uses Supabase for authentication and PostgreSQL database services.

### 4.1 Create a Supabase Project

1. Open https://supabase.com/
2. Sign in to your account.
3. Create a new project.
4. Select a database password and save it securely.
5. Wait until the project is ready.

### 4.2 Configure the Database

Open:

**Supabase Dashboard → SQL Editor**

Run the following SQL file from the project:

```text
SiteLedger_AI_Backend/sql/01_supabase_schema.sql
```

This initializes the database schema, required roles, tables, relationships and access policies.

### 4.3 Create the Application Database Login

### 4.4 Configure Supabase Authentication

Open:

**Supabase Dashboard → Authentication → Providers → Email**

Enable email/password authentication.

If email confirmation is enabled, users must confirm their email address before signing in.

### 4.5 Obtain Supabase API Credentials

Open:

**Supabase Dashboard → Project Settings → API**

Obtain:

- Project URL
- Publishable Key

These values will be configured in the backend environment file.

### 4.6 Obtain the PostgreSQL Connection String

Open:

**Supabase Dashboard → Connect → Session Pooler**

Copy the PostgreSQL connection details for the application login.

Use the `siteledger_app` database username and its password.

Ensure the connection string includes:

```text
sslmode=require
```

Do not share your database password or connection string publicly.

---

## 5. Backend Environment Configuration

Navigate to:

```text
SiteLedger_AI_Backend/
```

Copy:

```text
.env.supabase.example
```

Rename the copy to:

```text
.env
```

Open `.env` and configure the following settings:

```env
DATABASE_URL=YOUR_POSTGRESQL_CONNECTION_STRING

SUPABASE_URL=YOUR_SUPABASE_PROJECT_URL

SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY

TOKEN_SECRET=YOUR_RANDOM_SECRET

AUTH_MODE=supabase

ALLOW_DEMO_LOGIN=false

ALLOW_LOCAL_SIGNUP=false
```

Keep the other required settings from the supplied environment template.

### Generate TOKEN_SECRET

Run this command locally:

```powershell
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

Copy the generated value into `TOKEN_SECRET`.

**Security requirements:**

- Never upload `.env` to GitHub.
- Never put database passwords in frontend files.
- Never expose `TOKEN_SECRET`.
- Never expose a Supabase secret/service-role key in the browser.
- Keep all private credentials on the backend.

### Document Storage

The default configuration uses:

```env
STORAGE_MODE=local
```

Uploaded documents are stored on the backend machine.

For a deployed multi-instance application, configure private Supabase Storage using the documented server-only credentials and storage SQL policy before deployment.

---

## 6. Run the Backend

Open the first PowerShell terminal.

Navigate to the project directory:

```powershell
cd "YOUR_PROJECT_PATH\SiteLedger_AI_Backend"
```

### Create a Virtual Environment

```powershell
py -3.12 -m venv .venv
```

### Activate the Environment

```powershell
.\.venv\Scripts\Activate.ps1
```

### Install Dependencies

```powershell
python -m pip install --upgrade pip
```

```powershell
pip install -r requirements.txt
```

### Configure Environment

If you have not already created the environment file:

```powershell
Copy-Item .env.supabase.example .env
```

Open `.env` and enter your Supabase configuration.

### Start Flask

```powershell
python app.py
```

The backend should start at:

```text
http://127.0.0.1:5000
```

Keep this terminal running while using the application.

---

## 7. Run the Frontend

Open a second PowerShell terminal.

Navigate to:

```powershell
cd "YOUR_PROJECT_PATH\SiteLedger_AI_Frontend"
```

### Install Dependencies

```powershell
npm ci
```

### Start the Development Server

```powershell
npm run dev
```

The frontend should be available at:

```text
http://127.0.0.1:5173
```

Open this address in your browser.

**Important:** Both backend and frontend terminals must remain running during local development.

---

## 8. Frontend and Backend Connection

By default, the frontend communicates with:

```text
http://127.0.0.1:5000
```

To change the backend API address, create:

```text
SiteLedger_AI_Frontend/.env.local
```

Add:

```env
VITE_API_BASE_URL=http://127.0.0.1:5000
```

Restart the Vite development server after changing frontend environment variables.

### Application Architecture

```text
           USER / BROWSER
                  |
                  v
          REACT FRONTEND
          (Vite - Port 5173)
                  |
                  | HTTP API Requests
                  v
           FLASK BACKEND
          (Port 5000)
                  |
          +-------+-------+
          |               |
          v               v
    SUPABASE AUTH     POSTGRESQL
    Authentication    Database
```

The browser signs users in through the application's authentication flow. The frontend obtains the Supabase access token and sends it with authenticated API requests.

The backend verifies authentication and performs authorized database operations.

The browser must never connect directly using private database credentials.

---

## 9. Local Development Without Supabase

A local-only configuration is available for development.

Copy:

```text
SiteLedger_AI_Backend/.env.example
```

To:

```text
SiteLedger_AI_Backend/.env
```

Configure the local development settings from the supplied template.

This mode uses local SQLite and local accounts.

It is intended for local development and is not the production Supabase configuration.

Demo login and sample seeding are disabled by default.

---

## 10. Implemented Application Workflows

The current application includes:

- User registration and sign-in.
- Supabase authentication and local development authentication.
- Owner-scoped project creation and retrieval.
- Private document uploads.
- PDF text extraction and document processing.
- Document listing and signed preview flow.
- BOQ record entry and editing.
- Construction progress record entry and editing.
- Source-document and ownership validation.
- Evidence-based audit runs.
- Audit findings and review decisions.
- Audit reports.
- CSV exports.
- Printable frontend reports.

---

## 11. Troubleshooting

### Backend does not start

Check:

```powershell
python --version
pip install -r requirements.txt
```

Ensure the correct virtual environment is activated.

### Database connection fails

Verify:

- `DATABASE_URL` is correct.
- Database username is `siteledger_app`.
- Password is correct.
- Session Pooler connection details are correct.
- `sslmode=require` is present.
- The required database roles and grants exist.

### Permission denied to set role

Verify that the login role has membership in `siteledger_backend`:

```sql
GRANT siteledger_backend TO siteledger_app;
```

Use the dedicated application login rather than relying on a broad administrator account.

### Supabase login fails

Check:

- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`
- Supabase email/password provider
- Email confirmation requirements
- Backend environment configuration

### Frontend cannot connect to backend

Ensure Flask is running at:

```text
http://127.0.0.1:5000
```

Check the frontend API configuration and restart Vite after modifying `.env.local`.

---

## 12. Security and Deployment Notes

- Use private environment variables for backend secrets.
- Use restricted database credentials.
- Do not expose Supabase service-role or secret keys to the frontend.
- Keep uploaded documents private.
- Verify ownership and authorization for project and document operations.
- Configure production CORS origins before deployment.
- Configure private cloud storage before deploying multiple backend instances.
- Test authentication, database permissions and tenant isolation before production use.

---

## 13. Honest Operating Limitations

1. No AI/ML model is enabled by default.
2. The audit workflow uses document parsing, retrieval and explicit validation rules.
3. Extracted BOQ and progress values must be checked against original source records.
4. Arbitrary scanned drawings, complex tables and site photographs are not automatically certified.
5. Audit findings are review assistance, not engineering certification, legal determinations, proof of fraud or payment approval.
6. Live Supabase connectivity, authentication, email delivery and storage must be tested using the actual project credentials and deployment environment.

---

## 14. Quick Start Reference

For an already configured project, use two terminals.

**Terminal 1 — Backend**

```powershell
cd .\SiteLedger_AI_Backend
.\.venv\Scripts\Activate.ps1
python app.py
```

**Terminal 2 — Frontend**

```powershell
cd .\SiteLedger_AI_Frontend
npm run dev
```

**Open in Browser**

```text
http://127.0.0.1:5173
```

---

**SiteLedger — XORVYNN**

Construction Project Documentation & Review Workspace.