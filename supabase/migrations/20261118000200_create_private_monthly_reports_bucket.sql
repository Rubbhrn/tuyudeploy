-- Private server-generated monthly reports. No client can access this bucket
-- through Storage's authenticated API; the Edge Function uses service_role
-- and returns short-lived signed URLs only after verifying the teacher.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'tuyu-monthly-reports',
  'TuYu monthly reports',
  false,
  10485760,
  array['application/pdf']::text[]
);

-- Restrictive policy also blocks any broader permissive client policy from
-- exposing objects in this dedicated bucket. service_role bypasses RLS.
create policy tuyu_monthly_reports_server_only
  on storage.objects as restrictive
  for all to anon, authenticated
  using (bucket_id <> 'tuyu-monthly-reports')
  with check (bucket_id <> 'tuyu-monthly-reports');
