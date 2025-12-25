-- =====================================================================
-- LIBRA TECH - RÉPARATION FINALE (À FAIRE DANS L'ORDRE)
-- =====================================================================

-- ÉTAPE 1 : AJOUT DU RÔLE (À EXÉCUTER SEUL)
-- 1. Effacez TOUT dans le SQL Editor.
-- 2. Collez UNIQUEMENT cette ligne ci-dessous et cliquez sur RUN :
ALTER TYPE user_role ADD VALUE IF NOT EXISTS 'supervisor';

-- =====================================================================
-- ÉTAPE 2 : RÉPARATION DES DROITS ET POLITIQUES (À FAIRE APRÈS)
-- 1. Effacez encore TOUT dans le SQL Editor.
-- 2. Collez TOUT le bloc ci-dessous et cliquez sur RUN :
-- =====================================================================

-- A. DROITS D'ACCÈS (C'est ce qui règle l'erreur "querying schema")
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO anon, authenticated;

-- B. MISE À JOUR DU COMPTE
UPDATE public.profiles SET role = 'admin' WHERE email = 'bessma.sarri@gmail.com';
UPDATE public.profiles SET role = 'admin' WHERE email = 'bouakkiz.zineb@gmail.com';

-- C. SIMPLIFICATION RLS (Pour débloquer l'accès)
DROP POLICY IF EXISTS "Books are viewable by everyone." ON public.books;
DROP POLICY IF EXISTS "Admins can manage books." ON public.books;
CREATE POLICY "Books are viewable by everyone." ON public.books FOR SELECT USING (true);
CREATE POLICY "Admins can manage books." ON public.books FOR ALL USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'admin'
);

DROP POLICY IF EXISTS "Users can see own loans." ON public.loans;
DROP POLICY IF EXISTS "Admins can see all loans." ON public.loans;
CREATE POLICY "Users can see own loans." ON public.loans FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Admins can see all loans." ON public.loans FOR SELECT USING (
  (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'admin'
);

-- D. RAFRAÎCHISSEMENT DU SYSTÈME
NOTIFY pgrst, 'reload schema';
