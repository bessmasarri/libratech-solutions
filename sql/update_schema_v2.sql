-- =====================================================================
-- LIBRA TECH - MISE À JOUR SCHÉMA V2 (GESTION ADMIN)
-- =====================================================================

-- 1. NOUVEAUX TYPES
DO $$ BEGIN
    CREATE TYPE book_status AS ENUM ('available', 'borrowed', 'reserved', 'maintenance');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- 2. MISE À JOUR DES TABLES
ALTER TABLE public.books ADD COLUMN IF NOT EXISTS status book_status DEFAULT 'available'::book_status;
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS renewals_count INTEGER DEFAULT 0;

-- 3. MISE À JOUR DES POLITIQUES (RLS)
-- On autorise les superviseurs partout où les admins sont autorisés

-- Sur les livres
DROP POLICY IF EXISTS "Admins can manage books." ON public.books;
CREATE POLICY "Admins can manage books." ON public.books FOR ALL USING (
  auth.uid() IN (SELECT id FROM public.profiles WHERE role IN ('admin', 'supervisor'))
);

-- Sur les emprunts
DROP POLICY IF EXISTS "Admins can see all loans." ON public.loans;
CREATE POLICY "Admins can see all loans." ON public.loans FOR ALL USING (
  auth.uid() IN (SELECT id FROM public.profiles WHERE role IN ('admin', 'supervisor'))
);

-- Sur les profils (pour que les admins voient tout le monde)
DROP POLICY IF EXISTS "Public profiles are viewable by everyone." ON public.profiles;
CREATE POLICY "Public profiles are viewable by everyone." ON public.profiles FOR SELECT USING (true);

-- Permettre aux admins de modifier les profils (ex: changer un rôle)
DROP POLICY IF EXISTS "Admins can manage profiles" ON public.profiles;
CREATE POLICY "Admins can manage profiles" ON public.profiles FOR ALL USING (
  auth.uid() IN (SELECT id FROM public.profiles WHERE role IN ('admin', 'supervisor'))
);

-- 4. RELOAD API
NOTIFY pgrst, 'reload schema';
