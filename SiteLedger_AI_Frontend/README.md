# SiteLedger Frontend

React 19 + Vite interface for the authenticated SiteLedger project workspace.

## Start

1. Install Node.js 22 LTS or newer.
2. In this folder run:

```powershell
npm ci
npm run dev
```

3. Open `http://127.0.0.1:5173`.

The frontend uses `http://127.0.0.1:5000` as its default backend address. If the backend is hosted elsewhere, create `.env.local` containing `VITE_API_BASE_URL=https://your-api-domain` and restart Vite. Do not put Supabase secret keys or database credentials in this folder.

## Application areas

- Dashboard and project workspace.
- Document register, upload and authorized preview.
- BOQ and progress record entry and editing.
- Audit execution, evidence findings and reviewer decisions.
- Report filtering, CSV export and print/PDF.
- Account sign-in, account registration and sign-out.

There is no browser-local demo mode or preloaded sample workspace. The frontend requires the backend and a valid account session.
