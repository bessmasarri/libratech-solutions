-- =====================================================================
-- LIBRA TECH - SYNCHRONISATION D'URGENCE DES PROFILS
-- =====================================================================

-- 1. S'ASSURER QUE LE TRIGGER EST BIEN INSTALLÉ POUR LE FUTUR
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    new.id,
    new.email,
    COALESCE(new.raw_user_meta_data->>'full_name', 'Nouvel Utilisateur'),
    COALESCE((new.raw_user_meta_data->>'role')::public.user_role, 'reader'::public.user_role)
  )
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = EXCLUDED.full_name;
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 2. SYNCHRONISATION MANUELLE (Répare les comptes existants sans profil)
INSERT INTO public.profiles (id, email, full_name, role)
SELECT 
    id, 
    email, 
    COALESCE(raw_user_meta_data->>'full_name', 'Utilisateur Importé'),
    CASE 
        WHEN email IN ('mahfouf.yousra@gmail.com', 'mahfouf.asma@gmail.com', 'bessma.sarri@gmail.com', 'bouakkiz.zineb@gmail.com') THEN 'admin'::public.user_role
        ELSE 'reader'::public.user_role
    END
FROM auth.users
ON CONFLICT (id) DO UPDATE SET
    role = CASE 
        WHEN public.profiles.email IN ('mahfouf.yousra@gmail.com', 'mahfouf.asma@gmail.com', 'bessma.sarri@gmail.com', 'bouakkiz.zineb@gmail.com') THEN 'admin'::public.user_role
        ELSE public.profiles.role
    END;

-- 3. ATTRIBUER LE RÔLE ADMIN À L'UTILISATEUR ACTUEL
-- On assure que cet email précis est admin
UPDATE public.profiles 
SET role = 'admin' 
WHERE email = 'mahfouf.asma@gmail.com';

-- 4. RELOAD API
-- Fin du script
