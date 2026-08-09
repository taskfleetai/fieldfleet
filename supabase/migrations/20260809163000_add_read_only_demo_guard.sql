-- Block write requests made with a TaskFleet-managed read-only demo account.
--
-- The marker belongs in auth.users.raw_app_meta_data so an authenticated user
-- cannot remove it. Deployments that do not tag a user with read_only_demo are
-- unaffected.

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
  is_read_only_demo boolean := COALESCE(
    (claims -> 'app_metadata' ->> 'read_only_demo')::boolean,
    false
  );
BEGIN
  IF is_read_only_demo AND request_method NOT IN ('GET', 'HEAD', 'OPTIONS') THEN
    RAISE EXCEPTION USING
      ERRCODE = '42501',
      MESSAGE = 'This FieldFleet demo is read-only.';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.enforce_read_only_demo() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.enforce_read_only_demo()
  TO anon, authenticated, service_role;

-- PostgREST calls this function after applying JWT claims and before executing
-- the requested table operation or RPC.
ALTER ROLE authenticator
  SET pgrst.db_pre_request = 'public.enforce_read_only_demo';

NOTIFY pgrst, 'reload config';
