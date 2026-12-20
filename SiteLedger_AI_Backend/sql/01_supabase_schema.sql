-- SiteLedger AI v2 : run once in Supabase SQL Editor as project administrator.
-- Fresh private schema avoids changing tables in public or altering existing customer data.
BEGIN;
CREATE SCHEMA IF NOT EXISTS siteledger;
REVOKE ALL ON SCHEMA siteledger FROM PUBLIC, anon, authenticated;
DO $$ BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='siteledger_backend') THEN
  CREATE ROLE siteledger_backend NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
 END IF;
END $$;

-- Required when the backend connects through Supabase Session Pooler as postgres.<project-ref>.
-- Allows the database session's postgres role to execute: SET LOCAL ROLE siteledger_backend.
-- Keep this grant; without it, API requests fail with permission denied to set role.
GRANT siteledger_backend TO postgres;

GRANT USAGE ON SCHEMA siteledger TO siteledger_backend;
SET LOCAL search_path = siteledger, pg_catalog;
CREATE OR REPLACE FUNCTION siteledger.actor_id() RETURNS uuid
 LANGUAGE sql STABLE SECURITY INVOKER SET search_path=pg_catalog
 AS $$ SELECT NULLIF(current_setting('siteledger.user_id',true),'')::uuid $$;
REVOKE ALL ON FUNCTION siteledger.actor_id() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION siteledger.actor_id() TO siteledger_backend;
CREATE TABLE IF NOT EXISTS profiles(id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE RESTRICT,email text NOT NULL,full_name text NOT NULL,created_at timestamptz NOT NULL);
CREATE TABLE IF NOT EXISTS projects(id uuid PRIMARY KEY,owner_id uuid NOT NULL REFERENCES profiles(id),name text NOT NULL,location_label text NOT NULL,description text NOT NULL,status text NOT NULL DEFAULT 'active' CHECK(status IN ('active','archived')),created_at timestamptz NOT NULL,UNIQUE(id,owner_id));
CREATE TABLE IF NOT EXISTS documents(id uuid PRIMARY KEY,project_id uuid NOT NULL,owner_id uuid NOT NULL,file_name text NOT NULL,category text NOT NULL,mime text NOT NULL,size_bytes integer NOT NULL CHECK(size_bytes BETWEEN 1 AND 10485760),sha256 text NOT NULL CHECK(sha256 ~ '^[a-f0-9]{64}$'),storage_path text NOT NULL,status text NOT NULL CHECK(status IN ('uploaded','processing','processed','failed')),notes text NOT NULL,created_at timestamptz NOT NULL,UNIQUE(id,project_id,owner_id),UNIQUE(project_id,sha256,category),FOREIGN KEY(project_id,owner_id) REFERENCES projects(id,owner_id));
CREATE TABLE IF NOT EXISTS document_pages(document_id uuid NOT NULL,project_id uuid NOT NULL,owner_id uuid NOT NULL,page integer NOT NULL CHECK(page>0),text text NOT NULL,method text NOT NULL,PRIMARY KEY(document_id,page),FOREIGN KEY(document_id,project_id,owner_id) REFERENCES documents(id,project_id,owner_id));
CREATE TABLE IF NOT EXISTS boq_items(id uuid PRIMARY KEY,project_id uuid NOT NULL,owner_id uuid NOT NULL,document_id uuid NOT NULL,item_code text NOT NULL,description text NOT NULL,unit text NOT NULL,approved_qty numeric(18,3) NOT NULL CHECK(approved_qty>=0),rate numeric(18,2) NOT NULL CHECK(rate>=0),source_page integer NOT NULL CHECK(source_page>0),source_row integer NOT NULL CHECK(source_row>0),verified boolean NOT NULL DEFAULT false,created_at timestamptz NOT NULL,updated_at timestamptz NOT NULL,UNIQUE(id,project_id,owner_id),FOREIGN KEY(document_id,project_id,owner_id) REFERENCES documents(id,project_id,owner_id),FOREIGN KEY(document_id,source_page) REFERENCES document_pages(document_id,page));
CREATE TABLE IF NOT EXISTS progress_records(id uuid PRIMARY KEY,project_id uuid NOT NULL,owner_id uuid NOT NULL,boq_id uuid NOT NULL,source_id uuid NOT NULL,evidence_id uuid,reported_qty numeric(18,3) NOT NULL CHECK(reported_qty>=0),unit text NOT NULL,work_date date NOT NULL,notes text NOT NULL,verified boolean NOT NULL DEFAULT false,created_at timestamptz NOT NULL,updated_at timestamptz NOT NULL,FOREIGN KEY(boq_id,project_id,owner_id) REFERENCES boq_items(id,project_id,owner_id),FOREIGN KEY(source_id,project_id,owner_id) REFERENCES documents(id,project_id,owner_id),FOREIGN KEY(evidence_id,project_id,owner_id) REFERENCES documents(id,project_id,owner_id));
CREATE TABLE IF NOT EXISTS variations(id uuid PRIMARY KEY,project_id uuid NOT NULL,owner_id uuid NOT NULL,boq_id uuid NOT NULL,document_id uuid NOT NULL,quantity_delta numeric(18,3) NOT NULL,approved boolean NOT NULL,notes text NOT NULL,created_at timestamptz NOT NULL,FOREIGN KEY(boq_id,project_id,owner_id) REFERENCES boq_items(id,project_id,owner_id),FOREIGN KEY(document_id,project_id,owner_id) REFERENCES documents(id,project_id,owner_id));
CREATE TABLE IF NOT EXISTS cost_records(id uuid PRIMARY KEY,project_id uuid NOT NULL,owner_id uuid NOT NULL,document_id uuid NOT NULL,label text NOT NULL,approved_amount numeric(18,2) NOT NULL CHECK(approved_amount>=0),reported_amount numeric(18,2) NOT NULL CHECK(reported_amount>=0),verified boolean NOT NULL,created_at timestamptz NOT NULL,FOREIGN KEY(document_id,project_id,owner_id) REFERENCES documents(id,project_id,owner_id));
CREATE TABLE IF NOT EXISTS schedule_activities(id uuid PRIMARY KEY,project_id uuid NOT NULL,owner_id uuid NOT NULL,document_id uuid NOT NULL,label text NOT NULL,planned_finish date NOT NULL,actual_finish date,verified boolean NOT NULL,created_at timestamptz NOT NULL,FOREIGN KEY(document_id,project_id,owner_id) REFERENCES documents(id,project_id,owner_id));
CREATE TABLE IF NOT EXISTS audit_runs(id uuid PRIMARY KEY,project_id uuid NOT NULL,owner_id uuid NOT NULL,status text NOT NULL CHECK(status IN ('queued','running','completed','partial','failed')),model_name text NOT NULL,document_ids jsonb NOT NULL CHECK(jsonb_typeof(document_ids)='array'),snapshot jsonb NOT NULL CHECK(jsonb_typeof(snapshot)='object'),steps jsonb NOT NULL CHECK(jsonb_typeof(steps)='array'),started_at timestamptz NOT NULL,completed_at timestamptz,error text,UNIQUE(id,owner_id),FOREIGN KEY(project_id,owner_id) REFERENCES projects(id,owner_id));
CREATE TABLE IF NOT EXISTS findings(id uuid PRIMARY KEY,audit_id uuid NOT NULL,owner_id uuid NOT NULL,category text NOT NULL,severity text NOT NULL CHECK(severity IN ('info','low','medium','high')),title text NOT NULL,details text NOT NULL,evidence_json jsonb NOT NULL CHECK(jsonb_typeof(evidence_json)='object'),status text NOT NULL CHECK(status IN ('needs_review','accepted','dismissed','resolved')),reviewed_by uuid REFERENCES profiles(id),reviewed_at timestamptz,reviewer_note text NOT NULL DEFAULT '',created_at timestamptz NOT NULL,UNIQUE(id,owner_id),FOREIGN KEY(audit_id,owner_id) REFERENCES audit_runs(id,owner_id));
CREATE TABLE IF NOT EXISTS finding_reviews(id uuid PRIMARY KEY,finding_id uuid NOT NULL,owner_id uuid NOT NULL,status text NOT NULL CHECK(status IN ('needs_review','accepted','dismissed','resolved')),reviewer_note text NOT NULL,created_at timestamptz NOT NULL,FOREIGN KEY(finding_id,owner_id) REFERENCES findings(id,owner_id));
CREATE TABLE IF NOT EXISTS audit_events(id uuid PRIMARY KEY,audit_id uuid NOT NULL,owner_id uuid NOT NULL,event_type text NOT NULL,event_json jsonb NOT NULL,created_at timestamptz NOT NULL,FOREIGN KEY(audit_id,owner_id) REFERENCES audit_runs(id,owner_id));
CREATE INDEX IF NOT EXISTS idx_project_owner ON projects(owner_id);
CREATE INDEX IF NOT EXISTS idx_doc_project ON documents(project_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_boq_project ON boq_items(project_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_progress_project ON progress_records(project_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_variations_project ON variations(project_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_cost_project ON cost_records(project_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_schedule_project ON schedule_activities(project_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_runs_project ON audit_runs(project_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_findings_audit ON findings(audit_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_reviews_finding ON finding_reviews(finding_id,owner_id);
CREATE INDEX IF NOT EXISTS idx_events_audit ON audit_events(audit_id,owner_id);
-- Restricted backend role and transaction-scoped actor. Never expose this role's login to clients.
DO $$
DECLARE t text; field text;
BEGIN
 FOREACH t IN ARRAY ARRAY['profiles','projects','documents','document_pages','boq_items','progress_records','variations','cost_records','schedule_activities','audit_runs','findings','finding_reviews','audit_events'] LOOP
  field := CASE WHEN t='profiles' THEN 'id' ELSE 'owner_id' END;
  EXECUTE format('ALTER TABLE siteledger.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('ALTER TABLE siteledger.%I FORCE ROW LEVEL SECURITY',t);
  EXECUTE format('REVOKE ALL ON TABLE siteledger.%I FROM PUBLIC, anon, authenticated, siteledger_backend',t);
  EXECUTE format('DROP POLICY IF EXISTS owner_select ON siteledger.%I',t);
  EXECUTE format('DROP POLICY IF EXISTS owner_insert ON siteledger.%I',t);
  EXECUTE format('DROP POLICY IF EXISTS owner_update ON siteledger.%I',t);
  EXECUTE format('CREATE POLICY owner_select ON siteledger.%I FOR SELECT TO siteledger_backend USING (%I=siteledger.actor_id())',t,field);
  EXECUTE format('CREATE POLICY owner_insert ON siteledger.%I FOR INSERT TO siteledger_backend WITH CHECK (%I=siteledger.actor_id())',t,field);
  EXECUTE format('CREATE POLICY owner_update ON siteledger.%I FOR UPDATE TO siteledger_backend USING (%I=siteledger.actor_id()) WITH CHECK (%I=siteledger.actor_id())',t,field,field);
  EXECUTE format('GRANT SELECT, INSERT ON TABLE siteledger.%I TO siteledger_backend',t);
 END LOOP;
END $$;
-- No DELETE privileges, no content overwrite on findings, snapshots, or audit event history.
GRANT UPDATE(email,full_name) ON profiles TO siteledger_backend;
GRANT UPDATE(item_code,description,unit,approved_qty,rate,document_id,source_page,source_row,verified,updated_at) ON boq_items TO siteledger_backend;
GRANT UPDATE(boq_id,source_id,evidence_id,reported_qty,unit,work_date,notes,verified,updated_at) ON progress_records TO siteledger_backend;
GRANT UPDATE(status,steps,completed_at,error) ON audit_runs TO siteledger_backend;
GRANT UPDATE(status,reviewed_by,reviewed_at,reviewer_note) ON findings TO siteledger_backend;
COMMIT;
-- Create a dedicated LOGIN manually with a strong unique password; grant membership:
-- CREATE ROLE siteledger_app LOGIN NOINHERIT PASSWORD 'REPLACE_WITH_A_RANDOM_SECRET' NOBYPASSRLS;
-- GRANT siteledger_backend TO siteledger_app;
-- Use its PostgreSQL connection string in DATABASE_URL with sslmode=require.
-- Ensure it can SET ROLE siteledger_backend. Never use this login in a browser or public Data API.
