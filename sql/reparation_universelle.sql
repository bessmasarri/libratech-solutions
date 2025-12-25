-- =====================================================================
-- LIBRA TECH - RÉPARATION UNIVERSELLE DES PROFITS & RÔLES
-- =====================================================================

-- 1. Récupération de tous les utilisateurs de l'authentification vers les profils
-- Si un profil manque, il est créé. S'il existe, l'email est mis à jour.
INSERT INTO public.profiles (id, email, role)
SELECT id, email, 'reader'::public.user_role
FROM auth.users
ON CONFLICT (id) DO UPDATE SET email = EXCLUDED.email;

-- 2. Attribution forcée des droits "Responsable" (Admin)
-- On utilise une liste d'emails pour être sûr de ne rater personne.
UPDATE public.profiles
SET role = 'admin'::public.user_role
WHERE email IN (
    'mahfouf.asma@gmail.com',
    'mahfouf.yousra@gmail.com',
    'bessma.sarri@gmail.com',
    'bouakkiz.zineb@gmail.com'
);

-- 3. Mise à jour du nom complet s'il est vide (optionnel pour le dashboard)
UPDATE public.profiles
SET full_name = 'Administrateur'
WHERE role = 'admin' AND (full_name IS NULL OR full_name = '');

-- 4. Rafraîchissement de l'API Supabase pour que les changements soient visibles
NOTIFY pgrst, 'reload schema';

-- Fin du script : Vous pouvez maintenant vous connecter.
