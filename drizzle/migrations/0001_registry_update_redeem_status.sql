CREATE OR REPLACE FUNCTION public.registry_update_redeem_status(
  p_redeem_code text,
  p_status text,
  p_source_site text DEFAULT 'unknown',
  p_notes text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  v_code TEXT := btrim(p_redeem_code);
  v_status TEXT := lower(btrim(p_status));
  v_found INT := 0;
BEGIN
  IF v_code IS NULL OR length(v_code) = 0 THEN
    RETURN jsonb_build_object('success', false, 'error', 'empty_code');
  END IF;

  IF v_status NOT IN ('pending', 'approved', 'already_used', 'invalid', 'rejected') THEN
    RETURN jsonb_build_object('success', false, 'error', 'invalid_status');
  END IF;

  UPDATE public.redeem_codes
  SET status = v_status,
      notes = COALESCE(p_notes, notes),
      reviewed_at = now(),
      updated_at = now()
  WHERE upper(redeem_code) = upper(v_code) OR upper(code) = upper(v_code);
  GET DIAGNOSTICS v_found = ROW_COUNT;

  IF v_found = 0 THEN
    UPDATE public.redeem_codes_archive
    SET status = v_status,
        notes = COALESCE(p_notes, notes),
        reviewed_at = now(),
        updated_at = now()
    WHERE upper(redeem_code) = upper(v_code);
    GET DIAGNOSTICS v_found = ROW_COUNT;

    IF v_found = 0 THEN
      -- Code not seen anywhere yet: record it directly with the given status
      INSERT INTO public.redeem_codes (player_id, redeem_code, code, username, status, source_site, notes, reviewed_at)
      VALUES ('Registry update', v_code, v_code, 'Registry', v_status, p_source_site, p_notes, now());
      RETURN jsonb_build_object('success', true, 'created', true, 'status', v_status);
    END IF;
  END IF;

  RETURN jsonb_build_object('success', true, 'created', false, 'status', v_status, 'updated', v_found);
END;
$function$;