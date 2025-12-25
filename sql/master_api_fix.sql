-- =====================================================================
-- LIBRA TECH - REPARAȚION MASTER API (PostgREST)
-- =====================================================================

-- 1. DROITS SUR LE SCHÉMA PUBLIC POUR LES RÔLES SUPABASE
-- On s'assure que l'API peut TOUT voir
GRANT USAGE ON SCHEMA public TO postgres, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO postgres, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO postgres, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO postgres, anon, authenticated, service_role;

GRANT ALL ON ALL TABLES IN SCHEMA public TO postgres, anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO postgres, anon, authenticated, service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO postgres, anon, authenticated, service_role;

-- 2. DROITS SUR LES EXTENSIONS ET AUTRE SCHÉMAS UTILES
GRANT USAGE ON SCHEMA auth TO postgres, anon, authenticated, service_role;
GRANT USAGE ON SCHEMA extensions TO postgres, anon, authenticated, service_role;

-- 3. RÉINITIALISATION DU CACHE POSTGREST (TRÈS IMPORTANT)
-- On envoie le signal de rechargement 5 fois pour être sûr
NOTIFY pgrst, 'reload schema';
NOTIFY pgrst, 'reload schema';
NOTIFY pgrst, 'reload schema';

-- 4. VÉRIFICATION DE LA TABLE PROFILES
-- On s'assure qu'elle n'est pas "corrompue" pour l'API
ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 5. POLITIQUE RLS DE BASE POUR PROFILES (Lecture publique pour l'auth)
DROP POLICY IF EXISTS "Profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Profiles are viewable by everyone" ON public.profiles FOR SELECT USING (true);
