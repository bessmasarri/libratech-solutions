-- =====================================================================
-- LIBRA TECH - RESET MOT DE PASSE & RÔLE ADMIN
-- =====================================================================

DO $$
DECLARE
  target_email text := 'admin-plus@libratech.com'; -- Changez si besoin
  new_password text := 'Admin123!';              -- Nouveau mot de passe
BEGIN
  -- 1. Mise à jour du mot de passe dans auth.users
  UPDATE auth.users
  SET encrypted_password = crypt(new_password, gen_salt('bf')),
      email_confirmed_at = now(),
      updated_at = now(),
      raw_user_meta_data = raw_user_meta_data || '{"role": "admin"}'::jsonb
  WHERE email = target_email;

  -- 2. Mise à jour du rôle dans public.profiles (au cas où)
  UPDATE public.profiles
  SET role = 'admin'
  WHERE email = target_email;

  IF FOUND THEN
    RAISE NOTICE 'Mot de passe et rôle mis à jour pour %', target_email;
  ELSE
    RAISE NOTICE 'Utilisateur % non trouvé ! Vérifiez l''email.', target_email;
  END IF;
END $$;
