-- Run in a trusted DB session. Substitute an actual authorized caller UUID.
BEGIN;
SET LOCAL ROLE siteledger_backend;
SET LOCAL search_path TO siteledger,pg_catalog;
SELECT set_config('siteledger.user_id','00000000-0000-4000-8000-000000000000',true);
SELECT p.id,p.name,p.status,count(d.id) AS document_count
FROM projects p LEFT JOIN documents d ON d.project_id=p.id AND d.owner_id=p.owner_id
GROUP BY p.id,p.name,p.status ORDER BY p.name;
SELECT project_id,sum(approved_qty*rate) AS approved_boq_value
FROM boq_items WHERE verified GROUP BY project_id;
SELECT a.project_id,f.audit_id,f.id,f.category,f.severity,f.title,f.status
FROM findings f JOIN audit_runs a ON a.id=f.audit_id AND a.owner_id=f.owner_id
WHERE f.status='needs_review' ORDER BY f.created_at DESC;
SELECT id,project_id,status,document_ids,started_at,completed_at FROM audit_runs ORDER BY started_at DESC;
SELECT finding_id,status,reviewer_note,created_at FROM finding_reviews ORDER BY created_at DESC;
SELECT audit_id,event_type,event_json,created_at FROM audit_events ORDER BY created_at DESC;
ROLLBACK;
