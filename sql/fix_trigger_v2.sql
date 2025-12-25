-- =====================================================================
-- LIBRA TECH - RÉPARATION DU DÉCLENCHEUR (TRIGGER)
-- =====================================================================

-- 1. NETTOYAGE
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- 2. FONCTION ROBUSTE AVEC GESTION D'ERREURS
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
DECLARE
  v_role user_role;
  v_full_name text;
BEGIN
  -- Détermination du rôle avec sécurité
  BEGIN
    v_role := (new.raw_user_meta_data->>'role')::user_role;
  EXCEPTION WHEN OTHERS THEN
    v_role := 'reader'::user_role;
  END;

  IF v_role IS NULL THEN
    v_role := 'reader'::user_role;
  END IF;

  -- Détermination du nom
  v_full_name := coalesce(new.raw_user_meta_data->>'full_name', 'Utilisateur LibraTech');

  -- Insertion avec gestion de conflit (si l'utilisateur existe déjà dans profiles)
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (new.id, new.email, v_full_name, v_role)
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = EXCLUDED.full_name,
    role = EXCLUDED.role;

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. RÉ-ATTACHEMENT DU TRIGGER
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- 4. VÉRIFICATION DES PERMISSIONS SUR LA TABLE PROFILES
GRANT ALL ON public.profiles TO postgres, service_role;
GRANT SELECT ON public.profiles TO anon, authenticated;
GRANT UPDATE, INSERT ON public.profiles TO authenticated;
-- Important: le trigger est SECURITY DEFINER, donc il tourne en tant qu'owner (postgres).
