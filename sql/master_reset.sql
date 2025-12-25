-- =====================================================================
-- LIBRA TECH - RESET TOTAL & RÉPARATION (MASTER SCRIPT)
-- =====================================================================

-- 1. VIDAGE COMPLET (Données publiques)
TRUNCATE public.loans CASCADE;
TRUNCATE public.reservations CASCADE;
TRUNCATE public.books CASCADE;
TRUNCATE public.profiles CASCADE;

-- 2. VIDAGE DES UTILISATEURS (Auth)
-- Attention : Cela va déconnecter tout le monde et supprimer tous les comptes.
DELETE FROM auth.users;

-- 3. RÉPARATION DU TYPE ENUM (Si besoin)
DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_enum e ON t.oid = e.enumtypid WHERE t.typname = 'user_role' AND e.enumlabel = 'supervisor') THEN
        ALTER TYPE user_role ADD VALUE 'supervisor';
    END IF;
EXCEPTION WHEN OTHERS THEN 
    -- Si l'erreur transactionnelle arrive, ignorez cette partie et faites-le manuellement
    NULL;
END $$;

-- 4. RÉ-INSTALLATION DU DÉCLENCHEUR (TRIGGER) ULTRA-ROBUSTE
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    new.id, 
    new.email, 
    coalesce(new.raw_user_meta_data->>'full_name', 'Lecteur LibraTech'), 
    coalesce((new.raw_user_meta_data->>'role')::public.user_role, 'reader'::public.user_role)
  )
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = EXCLUDED.full_name,
    role = EXCLUDED.role;
  
  RETURN new;
EXCEPTION WHEN OTHERS THEN
  -- En cas d'erreur fatale, on force le rôle reader
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (new.id, new.email, 'Utilisateur LibraTech', 'reader'::public.user_role)
  ON CONFLICT (id) DO NOTHING;
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- 5. PERMISSIONS DE BASE
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
