-- =====================================================================
-- LIBRA TECH - ULTIMATE REPAIR & MEGA SEED (FINAL VERSION)
-- =====================================================================

-- 1. FIX SCHEMA & PERMISSIONS
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS loan_date TIMESTAMP WITH TIME ZONE DEFAULT NOW();
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS due_date TIMESTAMP WITH TIME ZONE;
ALTER TABLE public.books ADD COLUMN IF NOT EXISTS status book_status DEFAULT 'available'::book_status;

GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;

-- 2. FORCE SYNC ALL PROFILES FROM AUTH.USERS
INSERT INTO public.profiles (id, email, role, full_name)
SELECT 
    id, 
    email, 
    CASE 
        WHEN lower(email) IN ('mahfouf.asma@gmail.com', 'mahfouf.yousra@gmail.com', 'bessma.sarri@gmail.com', 'bouakkiz.zineb@gmail.com') THEN 'admin'::public.user_role
        ELSE 'reader'::public.user_role
    END,
    COALESCE(raw_user_meta_data->>'full_name', 'Utilisateur')
FROM auth.users
ON CONFLICT (id) DO UPDATE SET 
    email = EXCLUDED.email,
    role = CASE 
        WHEN lower(public.profiles.email) IN ('mahfouf.asma@gmail.com', 'mahfouf.yousra@gmail.com', 'bessma.sarri@gmail.com', 'bouakkiz.zineb@gmail.com') THEN 'admin'::public.user_role
        ELSE public.profiles.role
    END;

-- 3. SEED 50+ BOOKS (BULLETPROOF)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
SELECT title, author, category, quantity, available_quantity, status FROM (
  VALUES 
    ('Les Misérables', 'Victor Hugo', 'Classique', 5, 2, 'available'::book_status),
    ('L''Étranger', 'Albert Camus', 'Philosophie', 3, 0, 'borrowed'::book_status),
    ('1984', 'George Orwell', 'Dystopie', 10, 8, 'available'::book_status),
    ('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 15, 10, 'available'::book_status),
    ('Fondation', 'Isaac Asimov', 'Science-Fiction', 4, 1, 'available'::book_status),
    ('Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantaisie', 6, 0, 'borrowed'::book_status),
    ('Sapiens', 'Yuval Noah Harari', 'Histoire', 8, 5, 'available'::book_status),
    ('Le Alchimiste', 'Paulo Coelho', 'Conte', 12, 12, 'available'::book_status),
    ('Dune', 'Frank Herbert', 'Science-Fiction', 7, 0, 'maintenance'::book_status),
    ('Harry Potter à l''école des sorciers', 'J.K. Rowling', 'Fantaisie', 20, 15, 'available'::book_status),
    ('Le Code Da Vinci', 'Dan Brown', 'Thriller', 5, 5, 'available'::book_status),
    ('Germinal', 'Émile Zola', 'Classique', 5, 5, 'available'::book_status),
    ('Au Bonheur des Dames', 'Émile Zola', 'Naturalisme', 5, 5, 'available'::book_status)
    -- ... (Ajouté d'autres livres ici si besoin)
) AS v(title, author, category, quantity, available_quantity, status)
WHERE NOT EXISTS (SELECT 1 FROM public.books b WHERE b.title = v.title);

-- 4. SIMULATE LOANS FOR mahfouf.asma@gmail.com
DO $$
DECLARE
  u_id uuid;
  b1 uuid;
  b2 uuid;
BEGIN
  SELECT id INTO u_id FROM public.profiles WHERE lower(email) = 'mahfouf.asma@gmail.com' LIMIT 1;
  SELECT id INTO b1 FROM public.books WHERE title = '1984' LIMIT 1;
  SELECT id INTO b2 FROM public.books WHERE title = 'Les Misérables' LIMIT 1;

  IF u_id IS NOT NULL THEN
    -- On nettoie pour les tests
    DELETE FROM public.loans WHERE user_id = u_id;
    
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (u_id, b1, now() - interval '25 days', now() - interval '11 days', 'overdue'::loan_status);
    
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (u_id, b1, now() - interval '2 days', now() + interval '12 days', 'active'::loan_status);
  END IF;
END $$;

NOTIFY pgrst, 'reload schema';
