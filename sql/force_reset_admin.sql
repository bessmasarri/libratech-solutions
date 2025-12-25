-- =====================================================================
-- LIBRA TECH - RESET TOTAL ET CRÉATION ADMIN FORCÉE
-- =====================================================================

DO $$
DECLARE
  target_email text := 'mahfouf.asma@gmail.com';
  target_pass text := '123456'; -- Mot de passe de test
  target_id uuid;
BEGIN
  -- 1. On cherche si l'utilisateur existe déjà dans auth.users
  SELECT id INTO target_id FROM auth.users WHERE email = target_email;

  IF target_id IS NULL THEN
    -- S'il n'existe pas, on le crée proprement (ID aléatoire)
    target_id := gen_random_uuid();
    INSERT INTO auth.users (
      instance_id, id, aud, role, email, encrypted_password, 
      email_confirmed_at, last_sign_in_at, 
      raw_app_meta_data, raw_user_meta_data, created_at, updated_at
    )
    VALUES (
      '00000000-0000-0000-0000-000000000000', target_id, 'authenticated', 'authenticated', 
      target_email, crypt(target_pass, gen_salt('bf')), 
      now(), now(), 
      '{"provider":"email","providers":["email"]}', '{"role":"admin"}', now(), now()
    );
    RAISE NOTICE 'Utilisateur % créé avec succès.', target_email;
  ELSE
    -- S'il existe déjà, on force la réinitialisation du mot de passe et on confirme l'email
    UPDATE auth.users 
    SET encrypted_password = crypt(target_pass, gen_salt('bf')),
        email_confirmed_at = now(),
        raw_user_meta_data = '{"role":"admin"}'
    WHERE id = target_id;
    RAISE NOTICE 'Mot de passe et métadonnées réinitialisés pour %.', target_email;
  END IF;

  -- 2. On s'assure que le profil dans public.profiles est nickel
  -- On supprime l'ancien au cas où l'ID était différent
  DELETE FROM public.profiles WHERE email = target_email;
  
  INSERT INTO public.profiles (id, email, role, full_name)
  VALUES (target_id, target_email, 'admin', 'Asma Mahfouf');

  -- 3. Rafraîchissement
  NOTIFY pgrst, 'reload schema';

END $$;
