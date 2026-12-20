# SiteLedger API

Base URL for local development: `http://127.0.0.1:5000`. Protected routes require `Authorization: Bearer <Supabase access token>` in Supabase mode. JSON is used except for multipart uploads.

## Authentication
- `GET /health` or `GET /api/health`
- `POST /api/auth/register`: email, password, full_name. Supabase mode creates an account through Supabase Auth; email confirmation may be required.
- `POST /api/auth/login`: email, password.
- `GET /api/auth/me`: current authenticated account.

## Projects and documents
- `GET /api/projects`: projects owned by the current account.
- `POST /api/projects`: name, location_label, description.
- `GET /api/projects/:pid`
- `GET /api/projects/:pid/documents`
- `POST /api/projects/:pid/documents`: multipart file and category. PDF/CSV/PNG/JPG/JPEG/WEBP, maximum 10 MB.
- `GET /api/documents/:id`: document metadata and extracted pages.
- `GET /api/documents/:id/preview`: short-lived authorized preview URL.

## Structured records
- `GET/POST /api/projects/:pid/boq`
- `PATCH /api/boq-items/:id`
- `GET/POST /api/projects/:pid/progress`
- `PATCH /api/progress/:id`
- `GET/POST /api/projects/:pid/variations`
- `GET/POST /api/projects/:pid/cost-records`
- `GET/POST /api/projects/:pid/schedule`

## Audit and review
- `POST /api/projects/:pid/rag`: query and document_ids.
- `POST /api/projects/:pid/audits`: document_ids array.
- `GET /api/projects/:pid/audits`
- `GET /api/audits/:aid`
- `POST /api/audits/:aid/retry`
- `GET /api/audits/:aid/findings`
- `POST /api/findings/:fid/review`: status and reviewer_note.
- `GET /api/audits/:aid/events`
- `GET /api/audits/:aid/report`

## Notes
All project routes enforce account ownership. In Supabase mode, access tokens are validated through Supabase Auth and database operations use the configured PostgreSQL role/RLS design. No demo login or sample seed route is included. Audit output is evidence-based review assistance, not certification or payment approval.
