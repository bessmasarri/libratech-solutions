-- =====================================================================
-- LIBRA TECH - FIX ULTIME (Erreur Schema Query)
-- =====================================================================

-- 1. DROITS SUR LE SCHÉMA PUBLIC
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO anon, authenticated, service_role;

-- 2. RÉCUPÉRATION DU PROPRIÉTAIRE (Au cas où)
ALTER SCHEMA public OWNER TO postgres;

-- 3. VÉRIFICATION DES TABLES (S'assurer qu'elles existent)
-- Si une table manque, le reste du site plante.
-- Les tables devraient être : profiles, books, loans, reservations.

-- 4. FORCER LE RECHARGEMENT DU CACHE API (CRITIQUE)
-- Exécutez cette commande plusieurs fois si besoin.
NOTIFY pgrst, 'reload schema';

-- 5. VÉRIFICATION RLS
-- On s'assure que les politiques ne bloquent pas tout.
ALTER TABLE public.books DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;

-- 6. AJOUT D'UNE POLITIQUE DE LECTURE PUBLIQUE (Si absente)
DROP POLICY IF EXISTS "Public Read" ON public.books;
CREATE POLICY "Public Read" ON public.books FOR SELECT TO anon, authenticated USING (true);
