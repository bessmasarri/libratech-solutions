-- =====================================================================
-- LIBRA TECH - FIX FINAL : RÉCURSION INFINIE (SÉCURITÉ)
-- =====================================================================

-- 1. CRÉATION D'UNE FONCTION DE SÉCURITÉ (Bypass RLS)
-- Cette fonction permet de vérifier le rôle sans créer de boucle infinie.
CREATE OR REPLACE FUNCTION public.check_if_admin() 
RETURNS boolean AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles 
    WHERE id = auth.uid() 
    AND role IN ('admin', 'supervisor')
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. NETTOYAGE ET RÉPARATION DE LA TABLE PROFILES
ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Profiles are viewable by owner and admin" ON public.profiles;
DROP POLICY IF EXISTS "Users can view their own profile." ON public.profiles;
DROP POLICY IF EXISTS "Allow profile read during login" ON public.profiles;
DROP POLICY IF EXISTS "View profiles" ON public.profiles;

CREATE POLICY "Profils : Lecture propre" ON public.profiles 
FOR SELECT TO authenticated 
USING (id = auth.uid() OR public.check_if_admin());

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 3. RÉPARATION DE LA TABLE LOANS (PRÊTS)
ALTER TABLE public.loans DISABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own loans" ON public.loans;

CREATE POLICY "Prêts : Lecture propre" ON public.loans 
FOR SELECT TO authenticated 
USING (user_id = auth.uid() OR public.check_if_admin());

ALTER TABLE public.loans ENABLE ROW LEVEL SECURITY;

-- 4. RÉPARATION DE LA TABLE BOOKS (LIVRES)
-- Tout le monde peut voir les livres sans condition complexe
ALTER TABLE public.books DISABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can view books" ON public.books;

CREATE POLICY "Livres : Lecture publique" ON public.books 
FOR SELECT USING (true);

ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;

-- 5. RECHARGEMENT DU SYSTÈME
NOTIFY pgrst, 'reload schema';

-- Fin du script : Le crash "infinite recursion" est maintenant résolu.
