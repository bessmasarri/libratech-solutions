-- =====================================================================
-- LIBRA TECH - GIGA CLEAN : SUPPRESSION TOTALE DE LA RÉCURSION
-- =====================================================================

-- 1. DÉSACTIVATION TEMPORAIRE POUR LE NETTOYAGE
ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.books DISABLE ROW LEVEL SECURITY;

-- 2. SUPPRESSION AUTOMATIQUE DE TOUTES LES POLITIQUES EXISTANTES
-- (Boucle pour supprimer TOUT ce qui pourrait rester caché)
DO $$ 
DECLARE
    r RECORD;
BEGIN
    -- Pour la table PROFILES
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'profiles' AND schemaname = 'public') LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.profiles', r.policyname);
    END LOOP;
    
    -- Pour la table LOANS
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'loans' AND schemaname = 'public') LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.loans', r.policyname);
    END LOOP;
    
    -- Pour la table BOOKS
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'books' AND schemaname = 'public') LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.books', r.policyname);
    END LOOP;
END $$;

-- 3. MISE À JOUR DES DROITS DANS LE TOKEN (JWT)
-- Cela permet de vérifier le rôle sans interroger la table (évite la boucle)
UPDATE auth.users 
SET raw_user_meta_data = raw_user_meta_data || '{"role":"admin"}'::jsonb
WHERE lower(email) IN ('mahfouf.asma@gmail.com', 'mahfouf.yousra@gmail.com', 'bessma.sarri@gmail.com');

-- 4. INSTALLATION DES NOUVELLES POLITIQUES "PROPRES" (ZÉRO RECHERCHE TABLE)

-- LIVRES : Lecture publique totale
CREATE POLICY "Public_Read_Books" ON public.books 
FOR SELECT USING (true);

-- PROFILS : On regarde uniquement l'ID ou le grade dans le JWT (badge)
CREATE POLICY "Profiles_Access_JWT" ON public.profiles 
FOR SELECT TO authenticated 
USING (
  id = auth.uid() 
  OR (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor')
);

-- PRÊTS : On regarde uniquement l'ID ou le grade dans le JWT
CREATE POLICY "Loans_Access_JWT" ON public.loans 
FOR SELECT TO authenticated 
USING (
  user_id = auth.uid() 
  OR (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor')
);

-- 5. RÉ-ACTIVATION ET RELOAD
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;

-- Forcer le rechargement Supabase
NOTIFY pgrst, 'reload schema';

-- Fin du script : Crash "Recursion" supprimé définitivement.
