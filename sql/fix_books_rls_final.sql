-- =====================================================================
-- LIBRA TECH - FIX FINAL RLS POUR LA TABLE BOOKS
-- =====================================================================

-- 1. Nettoyage des anciennes politiques sur la table books
ALTER TABLE public.books DISABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Admins can manage books." ON public.books;
DROP POLICY IF EXISTS "Books are viewable by everyone." ON public.books;
DROP POLICY IF EXISTS "Books_Public_Read" ON public.books;
DROP POLICY IF EXISTS "Anyone can view books" ON public.books;
DROP POLICY IF EXISTS "Livres : Lecture publique" ON public.books;

-- 2. Création de la politique de LECTURE PUBLIQUE
-- Permet à tout le monde (authentifié ou non) de voir les livres
CREATE POLICY "Books_Select_Policy" ON public.books
FOR SELECT USING (true);

-- 3. Création de la politique de GESTION pour les Admins/Superviseurs
-- Basée sur le rôle stocké dans le JWT (plus rapide et évite la récursion)
CREATE POLICY "Books_Admin_Policy" ON public.books
FOR ALL TO authenticated
USING (
  (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor')
)
WITH CHECK (
  (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'supervisor')
);

-- 4. Ré-activation de la sécurité
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;

-- 5. [IMPORTANT] Mise à jour des métadonnées pour les administrateurs connus
-- Si vous êtes connecté et que l'ajout ne marche toujours pas, déconnectez-vous et reconnectez-vous.
UPDATE auth.users 
SET raw_user_meta_data = raw_user_meta_data || '{"role":"admin"}'::jsonb
WHERE lower(email) IN (
  'mahfouf.asma@gmail.com', 
  'mahfouf.yousra@gmail.com', 
  'bessma.sarri@gmail.com', 
  'bouakkiz.zineb@gmail.com'
);

-- 6. Synchronisation de la table profiles au cas où
UPDATE public.profiles
SET role = 'admin'
WHERE lower(email) IN (
  'mahfouf.asma@gmail.com', 
  'mahfouf.yousra@gmail.com', 
  'bessma.sarri@gmail.com', 
  'bouakkiz.zineb@gmail.com'
);

-- Fin du script. 
-- RELOAD SCHEMA pour appliquer les changements immédiatement
NOTIFY pgrst, 'reload schema';
