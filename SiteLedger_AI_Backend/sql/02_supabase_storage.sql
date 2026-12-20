-- Optional Supabase Storage private bucket. Run after schema.
INSERT INTO storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
VALUES ('siteledger-private','siteledger-private',false,10485760,ARRAY['application/pdf','text/csv','image/jpeg','image/png','image/webp'])
ON CONFLICT (id) DO NOTHING;
-- Ensure the bucket is private if an existing bucket with the same name is present.
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM storage.buckets WHERE id='siteledger-private' AND public) THEN
  RAISE EXCEPTION 'Existing bucket is public. Use a new dedicated private bucket or secure it before proceeding.';
 END IF;
END $$;
-- Restrictive isolation policies deny direct anon/authenticated object operations for this bucket,
-- even if other permissive broad policies exist. Backend uses server-only Storage key and checks owner.
DO $$ DECLARE op text; BEGIN
 FOREACH op IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE'] LOOP
  EXECUTE format('DROP POLICY IF EXISTS siteledger_deny_%s ON storage.objects',lower(op));
  IF op='INSERT' THEN
   EXECUTE 'CREATE POLICY siteledger_deny_insert ON storage.objects AS RESTRICTIVE FOR INSERT TO anon, authenticated WITH CHECK (bucket_id <> ''siteledger-private'')';
  ELSIF op='UPDATE' THEN
   EXECUTE 'CREATE POLICY siteledger_deny_update ON storage.objects AS RESTRICTIVE FOR UPDATE TO anon, authenticated USING (bucket_id <> ''siteledger-private'') WITH CHECK (bucket_id <> ''siteledger-private'')';
  ELSE
   EXECUTE format('CREATE POLICY siteledger_deny_%s ON storage.objects AS RESTRICTIVE FOR %s TO anon, authenticated USING (bucket_id <> ''siteledger-private'')',lower(op),op);
  END IF;
 END LOOP;
END $$;
