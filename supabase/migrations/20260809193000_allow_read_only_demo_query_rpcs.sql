-- PostgREST invokes RPCs with POST even when the underlying function is a
-- read-only query. Permit demo calls only when every public overload is
-- explicitly declared STABLE or IMMUTABLE; VOLATILE (the default, and the
-- correct classification for mutating functions) remains blocked.

CREATE OR REPLACE FUNCTION public.enforce_read_only_demo()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  claims jsonb := COALESCE(
    NULLIF(current_setting('request.jwt.claims', true), '')::jsonb,
    '{}'::jsonb
  );
  request_method text := upper(
    COALESCE(NULLIF(current_setting('request.method', true), ''), 'GET')
  );
  request_path text := COALESCE(
    NULLIF(current_setting('request.path', true), ''),
    ''
  );
  is_read_only_demo boolean := COALESCE(
    (claims -> 'app_metadata' ->> 'read_only_demo')::boolean,
    false
  );
  rpc_name text;
  is_read_only_rpc boolean := false;
BEGIN
  IF NOT is_read_only_demo OR request_method IN ('GET', 'HEAD', 'OPTIONS') THEN
    RETURN;
  END IF;

  IF request_method = 'POST' AND request_path ~ '^/rpc/[a-zA-Z0-9_]+$' THEN
    rpc_name := split_part(request_path, '/', 3);

    SELECT count(*) > 0 AND bool_and(proc.provolatile IN ('i', 's'))
      INTO is_read_only_rpc
      FROM pg_catalog.pg_proc AS proc
      JOIN pg_catalog.pg_namespace AS namespace
        ON namespace.oid = proc.pronamespace
     WHERE namespace.nspname = 'public'
       AND proc.proname = rpc_name
       AND proc.prokind = 'f';
  END IF;

  IF NOT is_read_only_rpc THEN
    RAISE EXCEPTION USING
      ERRCODE = '42501',
      MESSAGE = 'This FieldFleet demo is read-only.';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.enforce_read_only_demo() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.enforce_read_only_demo()
  TO anon, authenticated, service_role;

NOTIFY pgrst, 'reload schema';
