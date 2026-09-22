ALTER TABLE public.redeem_codes ADD COLUMN IF NOT EXISTS source_site text;
ALTER TABLE public.redeem_codes_archive ADD COLUMN IF NOT EXISTS source_site text;

CREATE OR REPLACE FUNCTION public.registry_submit_redeem_code(
  p_player_id text,
  p_redeem_code text,
  p_username text,
  p_source_site text DEFAULT 'unknown',
  p_status text DEFAULT 'pending'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  v_status TEXT;
  v_site TEXT;
  v_code TEXT := btrim(p_redeem_code);
BEGIN
  IF v_code IS NULL OR length(v_code) = 0 THEN
    RETURN jsonb_build_object('success', false, 'duplicate', false, 'status', 'invalid', 'error', 'empty_code');
  END IF;

  SELECT status, source_site INTO v_status, v_site
  FROM public.redeem_codes
  WHERE upper(redeem_code) = upper(v_code) OR upper(code) = upper(v_code)
  LIMIT 1;

  IF FOUND THEN
    RETURN jsonb_build_object('success', false, 'duplicate', true,
      'status', COALESCE(v_status, 'pending'), 'source_site', v_site);
  END IF;

  SELECT status, source_site INTO v_status, v_site
  FROM public.redeem_codes_archive
  WHERE upper(redeem_code) = upper(v_code)
  ORDER BY archived_at DESC
  LIMIT 1;

  IF FOUND THEN
    RETURN jsonb_build_object('success', false, 'duplicate', true,
      'status', COALESCE(v_status, 'already_used'), 'source_site', v_site, 'archived', true);
  END IF;

  INSERT INTO public.redeem_codes (player_id, redeem_code, code, username, status, user_id, source_site)
  VALUES (p_player_id, v_code, v_code, p_username,
          COALESCE(NULLIF(p_status, ''), 'pending'), auth.uid(), p_source_site);

  RETURN jsonb_build_object('success', true, 'duplicate', false,
    'status', COALESCE(NULLIF(p_status, ''), 'pending'), 'source_site', p_source_site);
EXCEPTION WHEN unique_violation THEN
  RETURN jsonb_build_object('success', false, 'duplicate', true, 'status', 'pending');
END;
$function$;

CREATE OR REPLACE FUNCTION public.registry_check_redeem_code(p_redeem_code text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  v_status TEXT;
  v_site TEXT;
  v_code TEXT := btrim(p_redeem_code);
BEGIN
  SELECT status, source_site INTO v_status, v_site
  FROM public.redeem_codes
  WHERE upper(redeem_code) = upper(v_code) OR upper(code) = upper(v_code)
  LIMIT 1;

  IF FOUND THEN
    RETURN jsonb_build_object('exists', true, 'status', COALESCE(v_status, 'pending'), 'source_site', v_site);
  END IF;

  SELECT status, source_site INTO v_status, v_site
  FROM public.redeem_codes_archive
  WHERE upper(redeem_code) = upper(v_code)
  ORDER BY archived_at DESC
  LIMIT 1;

  IF FOUND THEN
    RETURN jsonb_build_object('exists', true, 'status', COALESCE(v_status, 'already_used'), 'source_site', v_site, 'archived', true);
  END IF;

  RETURN jsonb_build_object('exists', false, 'status', 'new');
END;
$function$;

CREATE INDEX IF NOT EXISTS idx_redeem_codes_code_upper ON public.redeem_codes (upper(redeem_code));
CREATE INDEX IF NOT EXISTS idx_redeem_codes_archive_code_upper ON public.redeem_codes_archive (upper(redeem_code));