-- =====================================================================
-- LIBRA TECH - FIX NUCLÉAIRE : SUPPRESSION DE LA RÉCURSION (JWT)
-- =====================================================================

-- 1. NETTOYAGE COMPLET DES POLITIQUES (On repart de zéro)
ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.books DISABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Profils : Lecture propre" ON public.profiles;
DROP POLICY IF EXISTS "Prêts : Lecture propre" ON public.loans;
DROP POLICY IF EXISTS "Livres : Lecture publique" ON public.books;
DROP POLICY IF EXISTS "Profiles are viewable by owner and admin" ON public.profiles;
DROP POLICY IF EXISTS "Users can view their own loans" ON public.loans;
DROP POLICY IF EXISTS "Anyone can view books" ON public.books;

-- 2. MISE À JOUR DES MÉTADONNÉES AUTH (Critique pour éviter la récursion)
-- On s'assure que Supabase connaît votre rôle directement dans votre jeton (JWT)
-- cela évite d'avoir à lire la table 'profiles' pour vérifier les droits.
UPDATE auth.users 
SET raw_user_meta_data = raw_user_meta_data || '{"role":"admin"}'::jsonb
WHERE lower(email) IN ('mahfouf.asma@gmail.com', 'mahfouf.yousra@gmail.com', 'bessma.sarri@gmail.com');

-- 3. NOUVELLES POLITIQUES BASÉES SUR LE JWT (ZÉRO RÉCURSION)

-- Table PROFILES : On regarde le rôle dans le JWT, pas dans la table elle-même !
CREATE POLICY "Profiles_Access_JWT" ON public.profiles 
FOR SELECT TO authenticated 
USING (
  id = auth.uid() 
  OR (auth.jwt() -> 'user_metadata' ->> 'role') = 'admin'
  OR (auth.jwt() -> 'user_metadata' ->> 'role') = 'supervisor'
);

-- Table LOANS : Idem, lecture via JWT
CREATE POLICY "Loans_Access_JWT" ON public.loans 
FOR SELECT TO authenticated 
USING (
  user_id = auth.uid() 
  OR (auth.jwt() -> 'user_metadata' ->> 'role') = 'admin'
  OR (auth.jwt() -> 'user_metadata' ->> 'role') = 'supervisor'
);

-- Table BOOKS : Toujours public pour la lecture
CREATE POLICY "Books_Public_Read" ON public.books 
FOR SELECT TO authenticated, anon 
USING (true);

-- 4. RÉ-ACTIVATION
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;

-- 5. RELOAD FINAL
NOTIFY pgrst, 'reload schema';

-- Fin du script. La boucle infinie est maintenant PHYSIQUEMENT impossible.
