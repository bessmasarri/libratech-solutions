-- =====================================================================
-- LIBRA TECH - RÉPARATION STRUCTURE & SEED FINAL (V8)
-- =====================================================================

-- 1. RÉPARATION DE LA TABLE LOANS (AJOUT DES COLONNES MANQUANTES)
-- On s'assure que toutes les colonnes nécessaires au dashboard existent.
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS loan_date TIMESTAMP WITH TIME ZONE DEFAULT NOW();
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS due_date TIMESTAMP WITH TIME ZONE;
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS return_date TIMESTAMP WITH TIME ZONE;
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS renewals_count INTEGER DEFAULT 0;

-- 2. RÉPARATION DE LA TABLE BOOKS
ALTER TABLE public.books ADD COLUMN IF NOT EXISTS status book_status DEFAULT 'available'::book_status;

-- 3. RÉPARATION DES PERMISSIONS
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;

-- 4. INSERTION DE LIVRES (VERSION SÉCURISÉE)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
SELECT title, author, category, quantity, available_quantity, status FROM (
  VALUES 
    ('Les Misérables', 'Victor Hugo', 'Classique', 5, 2, 'available'::book_status),
    ('1984', 'George Orwell', 'Dystopie', 10, 8, 'available'::book_status),
    ('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 15, 10, 'available'::book_status),
    ('Dune', 'Frank Herbert', 'Science-Fiction', 7, 0, 'maintenance'::book_status),
    ('Au Bonheur des Dames', 'Émile Zola', 'Naturalisme', 5, 5, 'available'::book_status)
) AS v(title, author, category, quantity, available_quantity, status)
WHERE NOT EXISTS (SELECT 1 FROM public.books b WHERE b.title = v.title);

-- 5. INSERTION DE DONNÉES DE TEST SUR VOTRE COMPTE ADMIN
DO $$
DECLARE
  current_admin_id uuid;
  book_overdue_id uuid;
  book_active_id uuid;
BEGIN
  -- Récupérer votre ID d'admin connecté
  SELECT id INTO current_admin_id FROM public.profiles WHERE role = 'admin' LIMIT 1;
  
  -- Récupérer les IDs des livres
  SELECT id INTO book_overdue_id FROM public.books WHERE title = '1984' LIMIT 1;
  SELECT id INTO book_active_id FROM public.books WHERE title = 'Les Misérables' LIMIT 1;

  IF current_admin_id IS NOT NULL THEN
    -- Nettoyer les anciens tests pour repartir sur du propre
    DELETE FROM public.loans WHERE user_id = current_admin_id;

    -- SCÉNARIO 1 : EMPRUNT EN RETARD (IL Y A 10 JOURS)
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (current_admin_id, book_overdue_id, (now() - interval '25 days'), (now() - interval '10 days'), 'overdue'::loan_status);

    -- SCÉNARIO 2 : EMPRUNT EN COURS (OK)
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (current_admin_id, book_active_id, (now() - interval '3 days'), (now() + interval '11 days'), 'active'::loan_status);

    RAISE NOTICE 'Structure réparée et données de test injectées sur votre compte !';
  END IF;
END $$;

-- 6. RELOAD API
NOTIFY pgrst, 'reload schema';
