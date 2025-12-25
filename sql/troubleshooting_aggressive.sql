-- =====================================================================
-- LIBRA TECH - TROUBLESHOOTING AGRESSIF & DIAGNOSTIC
-- =====================================================================

-- 1. DIAGNOSTIC (À VERIFIER DANS LES RESULTATS SI POSSIBLE)
-- Ce bloc va tenter de voir si l'utilisateur existe dans les deux tables.
DO $$
DECLARE
    auth_count int;
    prof_count int;
    target_email text := 'mahfouf.asma@gmail.com';
BEGIN
    SELECT count(*) INTO auth_count FROM auth.users WHERE lower(email) = lower(target_email);
    SELECT count(*) INTO prof_count FROM public.profiles WHERE lower(email) = lower(target_email);
    
    RAISE NOTICE 'Diagnostic : Auth users found: %, Profiles found: %', auth_count, prof_count;
END $$;

-- 2. RÉPARATION AGRESSIVE (FORÇAGE)
-- On vide et on resynchronise proprement pour cet utilisateur précis
DO $$
DECLARE
    user_id uuid;
    target_email text := 'mahfouf.asma@gmail.com';
BEGIN
    -- Récupérer l'ID réel depuis la table auth
    SELECT id INTO user_id FROM auth.users WHERE lower(email) = lower(target_email);
    
    IF user_id IS NOT NULL THEN
        -- Supprimer si un profil corrompu existe déjà
        DELETE FROM public.profiles WHERE id = user_id OR lower(email) = lower(target_email);
        
        -- Insérer tout neuf
        INSERT INTO public.profiles (id, email, full_name, role)
        VALUES (
            user_id, 
            lower(target_email), 
            'Asma Mahfouf', 
            'admin'::public.user_role
        );
        
        RAISE NOTICE 'Profil recréé avec succès pour %', target_email;
    ELSE
        RAISE NOTICE 'ERREUR : L''email % n''existe pas dans auth.users. Vérifiez l''orthographe.', target_email;
    END IF;
END $$;

-- 3. VÉRIFICATION ET RÉPARATION DES PERMISSIONS RLS
-- On s'assure que les utilisateurs authentifiés PEUVENT lire leur propre profil.
DROP POLICY IF EXISTS "Users can view their own profile." ON public.profiles;
CREATE POLICY "Users can view their own profile." ON public.profiles
FOR SELECT USING (auth.uid() = id);

-- On ajoute une police temporaire plus large pour débloquer le login
DROP POLICY IF EXISTS "Allow profile read during login" ON public.profiles;
CREATE POLICY "Allow profile read during login" ON public.profiles
FOR SELECT TO authenticated USING (true);

-- 4. RELOAD
NOTIFY pgrst, 'reload schema';
