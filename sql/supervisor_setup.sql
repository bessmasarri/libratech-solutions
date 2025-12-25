-- ========================================================
-- LIBRA TECH - SUPERVISOR SETUP (V8)
-- ========================================================

-- 1. CREATE SUPERUSER ACCOUNT
-- Email: superuser@lts.com
-- Password: SUPERuser1234@
DELETE FROM auth.users WHERE email = 'superuser@lts.com';

INSERT INTO auth.users (
  instance_id,
  id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  raw_app_meta_data,
  raw_user_meta_data,
  created_at,
  updated_at
) VALUES (
  '00000000-0000-0000-0000-000000000000',
  'f0eebc99-9c0b-4ef8-bb6d-6bb9bd380a00',
  'authenticated',
  'authenticated',
  'superuser@lts.com',
  crypt('SUPERuser1234@', gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}',
  '{"full_name":"Le Superviseur","role":"supervisor"}',
  now(),
  now()
);

-- Ensure profile exists
INSERT INTO public.profiles (id, email, full_name, role)
VALUES ('f0eebc99-9c0b-4ef8-bb6d-6bb9bd380a00', 'superuser@lts.com', 'Le Superviseur', 'supervisor')
ON CONFLICT (id) DO UPDATE SET role = 'supervisor';


-- 2. CREATE ADMIN CREATION RPC
-- This allows the Supervisor to create "Responsable" accounts.
CREATE OR REPLACE FUNCTION public.create_admin_user(
    p_email text, 
    p_password text, 
    p_full_name text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = auth, public
AS $$
DECLARE
  v_user_id uuid;
BEGIN
  -- 1. Check if caller is supervisor
  IF (SELECT role FROM public.profiles WHERE id = auth.uid()) != 'supervisor' THEN
    RAISE EXCEPTION 'Accès refusé. Seul le superviseur peut créer des responsables.';
  END IF;

  -- 2. Generate new ID
  v_user_id := uuid_generate_v4();

  -- 3. Insert into auth.users
  INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    email_change,
    email_change_token_new,
    recovery_token
  ) VALUES (
    '00000000-0000-0000-0000-000000000000',
    v_user_id,
    'authenticated',
    'authenticated',
    p_email,
    crypt(p_password, gen_salt('bf')),
    now(),
    '{"provider":"email","providers":["email"]}',
    jsonb_strip_nulls(jsonb_build_object('full_name', p_full_name, 'role', 'admin')),
    now(),
    now(),
    '', '', '', ''
  );

  -- 4. Insert into public.profiles
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (v_user_id, p_email, p_full_name, 'admin')
  ON CONFLICT (id) DO UPDATE SET role = 'admin';

  RETURN v_user_id;
END;
$$;
