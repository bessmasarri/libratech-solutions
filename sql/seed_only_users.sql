-- =====================================================================
-- LIBRA TECH - SEED : 30 UTILISATEURS LECTEURS (SEUL)
-- =====================================================================

-- Note: Ce script utilise l'extension pgcrypto pour le hachage des mots de passe.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  target_email text;
  target_pass text := '123456'; -- Mot de passe unique pour tous les tests
  target_id uuid;
BEGIN
  FOR i IN 1..30 LOOP
    target_email := 'user' || i || '@gmail.com';
    
    -- 1. Vérifie si l'utilisateur existe déjà dans l'authentification
    SELECT id INTO target_id FROM auth.users WHERE email = target_email;
    
    IF target_id IS NULL THEN
      -- 2. Création dans auth.users
      target_id := gen_random_uuid();
      INSERT INTO auth.users (
        instance_id, id, aud, role, email, encrypted_password, 
        email_confirmed_at, last_sign_in_at, 
        raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
        confirmation_token, recovery_token, email_change_token_new, email_change
      )
      VALUES (
        '00000000-0000-0000-0000-000000000000', target_id, 'authenticated', 'authenticated', 
        target_email, crypt(target_pass, gen_salt('bf')), 
        now(), now(), 
        '{"provider":"email","providers":["email"]}', '{"role":"reader"}', now(), now(),
        '', '', '', ''
      );
      
      -- 3. Création automatique du profil (si le trigger n'a pas fonctionné)
      INSERT INTO public.profiles (id, email, full_name, role)
      VALUES (target_id, target_email, 'Utilisateur ' || i, 'reader'::public.user_role)
      ON CONFLICT (id) DO NOTHING;

      RAISE NOTICE 'Utilisateur % créé.', target_email;
    ELSE
      -- Mise à jour du mot de passe si l'utilisateur existe déjà
      UPDATE auth.users 
      SET encrypted_password = crypt(target_pass, gen_salt('bf')),
          email_confirmed_at = now()
      WHERE id = target_id;
      
      RAISE NOTICE 'Mot de passe mis à jour pour %.', target_email;
    END IF;
  END LOOP;
END $$;

-- 4. RELOAD API
NOTIFY pgrst, 'reload schema';
