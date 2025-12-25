-- =====================================================================
-- LIBRA TECH - RECHARGE SCHÉMA ET PERMISSIONS TOTALES (FINAL)
-- =====================================================================

-- 1. DROITS SUR LE SCHÉMA PUBLIC
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;

-- 2. DROITS SUR TOUTES LES TABLES (POUR TOUS LES RÔLES)
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO anon, authenticated, service_role;

-- 3. S'ASSURER QUE LES POLITIQUES RLS NE BLOQUENT RIEN POUR LES LECTEURS
-- Table BOOKS
DROP POLICY IF EXISTS "Anyone can view books" ON public.books;
CREATE POLICY "Anyone can view books" ON public.books FOR SELECT USING (true);

-- Table LOANS
DROP POLICY IF EXISTS "Users can view their own loans" ON public.loans;
CREATE POLICY "Users can view their own loans" ON public.loans FOR SELECT 
USING (auth.uid() = user_id OR (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('admin', 'supervisor'));

-- Table RESERVATIONS
DROP POLICY IF EXISTS "Users can view their own reservations" ON public.reservations;
CREATE POLICY "Users can view their own reservations" ON public.reservations FOR SELECT 
USING (auth.uid() = user_id OR (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('admin', 'supervisor'));

-- Table PROFILES
DROP POLICY IF EXISTS "View profiles" ON public.profiles;
CREATE POLICY "View profiles" ON public.profiles FOR SELECT USING (true);

-- 4. FORCER LA RECHARGE DU SCHÉMA (Le plus important pour PostgREST)
-- On le fait plusieurs fois pour être sûr
SELECT pg_notify('pgrst', 'reload schema');
NOTIFY pgrst, 'reload schema';

-- On vérifie aussi si les types enums sont bien accessibles
GRANT USAGE ON TYPE public.book_status TO anon, authenticated, service_role;
GRANT USAGE ON TYPE public.loan_status TO anon, authenticated, service_role;

-- FIN DU SCRIPT
