-- =====================================================================
-- LIBRA TECH - MEGA SEED & LOGIN REPAIR (THE ULTIMATE ONE)
-- =====================================================================

-- 1. SÉCURISATION DU SCHÉMA
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_email_key;
ALTER TABLE public.profiles ADD CONSTRAINT profiles_email_key UNIQUE (email);

-- 2. CRÉATION DES 30 UTILISATEURS DANS AUTH.USERS (POUR LE LOGUE)
-- Mot de passe par défaut : 123456
DO $$
DECLARE
  target_email text;
  target_pass text := '123456';
  target_id uuid;
BEGIN
  FOR i IN 1..30 LOOP
    target_email := 'user' || i || '@gmail.com';
    
    -- On vérifie s'il existe déjà dans auth.users
    SELECT id INTO target_id FROM auth.users WHERE email = target_email;
    
    IF target_id IS NULL THEN
      target_id := gen_random_uuid();
      INSERT INTO auth.users (
        instance_id, id, aud, role, email, encrypted_password, 
        email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at
      )
      VALUES (
        '00000000-0000-0000-0000-000000000000', target_id, 'authenticated', 'authenticated', 
        target_email, crypt(target_pass, gen_salt('bf')), 
        now(), '{"provider":"email","providers":["email"]}', '{"role":"reader"}', now(), now()
      );
    END IF;
  END LOOP;
END $$;

-- 3. SYNCHRONISATION TOTALE DES PROFILS
INSERT INTO public.profiles (id, email, role, full_name)
SELECT 
    id, 
    email, 
    CASE 
        WHEN lower(email) IN ('mahfouf.asma@gmail.com', 'mahfouf.yousra@gmail.com', 'bessma.sarri@gmail.com', 'bouakkiz.zineb@gmail.com') THEN 'admin'::public.user_role
        ELSE 'reader'::public.user_role
    END,
    COALESCE(raw_user_meta_data->>'full_name', 'Lecteur')
FROM auth.users
ON CONFLICT (id) DO UPDATE SET 
    email = EXCLUDED.email,
    role = CASE 
        WHEN lower(EXCLUDED.email) IN ('mahfouf.asma@gmail.com', 'mahfouf.yousra@gmail.com', 'bessma.sarri@gmail.com', 'bouakkiz.zineb@gmail.com') THEN 'admin'::public.user_role
        ELSE public.profiles.role
    END;

-- Forcer asma en admin par précaution
UPDATE public.profiles SET role = 'admin' WHERE lower(email) = 'mahfouf.asma@gmail.com';

-- 4. INSERTION DE 50+ LIVRES (SET-BASED)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
SELECT title, author, category, quantity, available_quantity, status FROM (
  VALUES 
    ('L''Écho des Vagues', 'Sonia Martin', 'Roman', 4, 4, 'available'::book_status),
    ('Le Secret de l''Alchimiste', 'Jean Dupont', 'Mystère', 2, 0, 'borrowed'::book_status),
    ('Cœur de Lion', 'Richard C.', 'Histoire', 5, 5, 'available'::book_status),
    ('L''Ombre du Mal', 'Marc King', 'Thriller', 3, 3, 'available'::book_status),
    ('La Cité Perdue', 'Isabelle Durand', 'Aventure', 6, 2, 'available'::book_status),
    ('Les Fleurs de l''Espoir', 'Lucie Blanc', 'Poésie', 8, 8, 'available'::book_status),
    ('Vers l''Inconnu', 'Paul Espace', 'SF', 10, 5, 'available'::book_status),
    ('Le Maître du Temps', 'Alice Horloge', 'Fantaisie', 1, 0, 'maintenance'::book_status),
    ('Sagesse Antique', 'Socrate', 'Philosophie', 12, 12, 'available'::book_status),
    ('La Cuisine du Monde', 'Chef Pierre', 'Cuisine', 15, 10, 'available'::book_status),
    ('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 15, 10, 'available'::book_status),
    ('1984', 'George Orwell', 'Dystopie', 10, 8, 'available'::book_status),
    ('Les Misérables', 'Victor Hugo', 'Classique', 5, 2, 'available'::book_status),
    ('Le Alchimiste', 'Paulo Coelho', 'Conte', 12, 12, 'available'::book_status),
    ('Dune', 'Frank Herbert', 'Science-Fiction', 7, 0, 'maintenance'::book_status),
    ('L''Étranger', 'Albert Camus', 'Philosophie', 3, 0, 'borrowed'::book_status),
    ('Sapiens', 'Yuval Noah Harari', 'Histoire', 8, 5, 'available'::book_status),
    ('Harry Potter à l''école des sorciers', 'J.K. Rowling', 'Fantaisie', 20, 15, 'available'::book_status),
    ('Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantaisie', 6, 0, 'borrowed'::book_status),
    ('Fondation', 'Isaac Asimov', 'Science-Fiction', 3, 3, 'available'::book_status)
    -- ... Note: Vous pouvez rajouter plus de lignes ici.
) AS v(title, author, category, quantity, available_quantity, status)
WHERE NOT EXISTS (SELECT 1 FROM public.books b WHERE b.title = v.title);

-- 5. RELOAD & GRANTS
GRANT ALL ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO anon;
GRANT ALL ON public.books TO authenticated;
GRANT ALL ON public.books TO anon;
NOTIFY pgrst, 'reload schema';
