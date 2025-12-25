-- =====================================================================
-- LIBRA TECH - CRÉATION MANUELLE D'UN ADMIN
-- =====================================================================

-- 1. CONFIGURATION (Changez les valeurs ici si besoin)
DO $$
DECLARE
  new_email text := 'admin-plus@libratech.com';  -- Email du nouvel admin
  new_password text := 'Admin123!';               -- Mot de passe
  new_name text := 'Responsable Adjoint';         -- Nom complet
  new_user_id uuid := uuid_generate_v4();
BEGIN

  -- 2. CRÉATION D'UTILISATEUR DANS AUTH.USERS
  -- On vérifie s'il n'existe pas déjà
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE email = new_email) THEN
    INSERT INTO auth.users (
      id, instance_id, aud, role, email, encrypted_password, 
      email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at
    ) VALUES (
      new_user_id,
      '00000000-0000-0000-0000-000000000000',
      'authenticated',
      'authenticated',
      new_email,
      crypt(new_password, gen_salt('bf')),
      now(),
      '{"provider":"email","providers":["email"]}',
      jsonb_build_object('full_name', new_name, 'role', 'admin'),
      now(),
      now()
    );

    -- 3. LE PROFIL SERA CRÉÉ AUTOMATIQUEMENT PAR LE TRIGGER
    -- (Grâce aux métadonnées 'role': 'admin' passées ci-dessus)

    RAISE NOTICE 'Utilisateur % créé avec succès. Le profil a été généré via le trigger.', new_email;
  ELSE
    RAISE NOTICE 'L''utilisateur % existe déjà.', new_email;
  END IF;

END $$;
