-- =====================================================================
-- LIBRA TECH - RÉPARATION MAÎTRE DES SCHÉMAS & TYPES (CRITIQUE)
-- =====================================================================

-- 1. DROITS DE BASE SUR LES SCHÉMAS
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT USAGE ON SCHEMA auth TO anon, authenticated, service_role;

-- 2. DROITS SUR LES TYPES ÉNUMÉRÉS (Souvent la cause des erreurs de sélection)
DO $$ 
BEGIN
    GRANT USAGE ON TYPE public.book_status TO anon, authenticated, service_role;
EXCEPTION WHEN others THEN NULL; END $$;

DO $$ 
BEGIN
    GRANT USAGE ON TYPE public.user_role TO anon, authenticated, service_role;
EXCEPTION WHEN others THEN NULL; END $$;

DO $$ 
BEGIN
    GRANT USAGE ON TYPE public.loan_status TO anon, authenticated, service_role;
EXCEPTION WHEN others THEN NULL; END $$;

-- 3. DROITS SUR TOUTES LES TABLES ET SÉQUENCES
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO anon, authenticated, service_role;

-- 4. RÉ-INITIALISATION DES POLITIQUES RLS (LIVRES)
-- On force l'accès en lecture pour TOUT LE MONDE sur les livres
ALTER TABLE public.books DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can view books" ON public.books;
CREATE POLICY "Anyone can view books" ON public.books FOR SELECT USING (true);

-- 5. RÉ-INITIALISATION DES POLITIQUES RLS (PRÊTS)
-- Un lecteur voit ses propres prêts, un admin voit tout.
ALTER TABLE public.loans DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own loans" ON public.loans;
CREATE POLICY "Users can view their own loans" ON public.loans FOR SELECT 
TO authenticated 
USING (
  auth.uid() = user_id 
  OR 
  (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('admin', 'supervisor')))
);

-- 6. RÉ-INITIALISATION DES POLITIQUES RLS (PROFILS)
ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Profiles are viewable by owner and admin" ON public.profiles;
CREATE POLICY "Profiles are viewable by owner and admin" ON public.profiles FOR SELECT
TO authenticated
USING (
  auth.uid() = id 
  OR 
  (EXISTS (SELECT 1 FROM public.profiles p2 WHERE p2.id = auth.uid() AND p2.role IN ('admin', 'supervisor')))
);

-- 7. FORÇAGE RECHARGEMENT POSTGREST (RELOAD SCHEMA)
-- On utilise plusieurs méthodes pour être certain
NOTIFY pgrst, 'reload schema';
SELECT pg_notify('pgrst', 'reload schema');

-- Réparation terminée. Veuillez rafraîchir le dashboard.
