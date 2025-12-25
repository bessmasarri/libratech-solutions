-- =====================================================================
-- LIBRA TECH - MASTER SEED & FIX FINAL (V10)
-- =====================================================================

-- 1. DÉSACTIVATION RLS POUR ÉVITER TOUTE RÉCURSION (RÉPARATION RADICALE)
-- On désactive et on réactive avec des règles ultra-simplifiées (sans appel de fonction)
ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.books DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations DISABLE ROW LEVEL SECURITY;

-- Nettoyage de toutes les politiques (Wipe)
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname, tablename FROM pg_policies WHERE schemaname = 'public') LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I', r.policyname, r.tablename);
    END LOOP;
END $$;

-- 2. NOUVELLES POLITIQUES "JWT-ONLY" (ZÉRO APPEL DE TABLE = ZÉRO RÉCURSION)
-- On utilise uniquement les métadonnées du jeton de connexion (JWT)

-- PROFILES : Lecture pour soi-même ou si on a le badge admin dans le JWT
CREATE POLICY "Profiles_Fast_Read" ON public.profiles FOR SELECT TO authenticated
USING (id = auth.uid() OR (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor'));

-- BOOKS : Lecture publique
CREATE POLICY "Books_Fast_Read" ON public.books FOR SELECT USING (true);
CREATE POLICY "Books_Admin_Write" ON public.books FOR ALL TO authenticated
USING ((auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor'));

-- LOANS : Lecture pour soi ou admin
CREATE POLICY "Loans_Fast_Read" ON public.loans FOR SELECT TO authenticated
USING (user_id = auth.uid() OR (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor'));

-- RESERVATIONS : Lecture pour soi ou admin
CREATE POLICY "Reservations_Fast_Read" ON public.reservations FOR SELECT TO authenticated
USING (user_id = auth.uid() OR (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor'));

-- Ré-activation propre
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations ENABLE ROW LEVEL SECURITY;

-- 3. INSERTION DE RÉSERVATIONS (POUR PEUPLER LE DASHBOARD)
DO $$
DECLARE
  u1 uuid; u2 uuid;
  b1 uuid; b2 uuid;
BEGIN
  SELECT id INTO u1 FROM public.profiles WHERE email = 'user1@gmail.com' LIMIT 1;
  SELECT id INTO u2 FROM public.profiles WHERE email = 'user2@gmail.com' LIMIT 1;
  SELECT id INTO b1 FROM public.books WHERE title = 'Fondation' LIMIT 1;
  SELECT id INTO b2 FROM public.books WHERE title = 'Sapiens' LIMIT 1;

  IF u1 IS NOT NULL AND b1 IS NOT NULL THEN
    INSERT INTO public.reservations (user_id, book_id, status)
    VALUES (u1, b1, 'pending'::reservation_status) ON CONFLICT DO NOTHING;
  END IF;

  IF u2 IS NOT NULL AND b2 IS NOT NULL THEN
    INSERT INTO public.reservations (user_id, book_id, status)
    VALUES (u2, b2, 'pending'::reservation_status) ON CONFLICT DO NOTHING;
  END IF;
END $$;

-- 4. MISE À JOUR CRITIQUE DU RÔLE DANS L'AUTHENTIFICATION (JWT)
-- C'est ce qui permet aux politiques RLS ci-dessus de fonctionner instantanément
UPDATE auth.users 
SET raw_user_meta_data = raw_user_meta_data || '{"role":"admin"}'::jsonb
WHERE lower(email) IN ('mahfouf.asma@gmail.com', 'mahfouf.yousra@gmail.com', 'bessma.sarri@gmail.com');

-- 5. RELOAD
NOTIFY pgrst, 'reload schema';
