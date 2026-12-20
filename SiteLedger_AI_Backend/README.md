# SiteLedger Backend

Flask API for authenticated construction project records, source document processing, BOQ/progress management and evidence-based audit review.

See the repository-level `README.md` for setup and Supabase configuration. The backend reads configuration from `SiteLedger_AI_Backend/.env`.

## API
- `GET /health` — service health and configured mode.
- `POST /api/auth/register` — account creation (Supabase Auth in hosted mode; local account in local mode).
- `POST /api/auth/login` — email/password sign-in.
- `GET /api/auth/me` — current authenticated account.
- `/api/projects` — owner-scoped project operations.
- Project document, BOQ, progress, audit, finding-review and report routes are documented in `docs/API.md`.

## Security notes
- All project data routes require a valid bearer access token.
- Supabase mode validates tokens with Supabase Auth and uses the configured PostgreSQL role/RLS setup.
- Never put database credentials, `TOKEN_SECRET`, or Supabase secret/service-role keys in the frontend.
- Demo login and sample seeding are not part of the application workflow.
- Keep `ML_ENABLED=false` unless a separately validated, real dataset and model have been reviewed and approved.
