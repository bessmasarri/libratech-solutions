-- =====================================================================
-- LIBRA TECH - GIGA SEED : MISE EN SITUATION RÉELLE (SCÉNARIOS)
-- =====================================================================

-- 1. INSERTION MASSIVE DES UTILISATEURS (30 LECTEURS)
DO $$
DECLARE
  target_email text;
  target_pass text := '123456';
  target_id uuid;
BEGIN
  FOR i IN 1..30 LOOP
    target_email := 'user' || i || '@gmail.com';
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
      
      INSERT INTO public.profiles (id, email, full_name, role)
      VALUES (target_id, target_email, 'Lecteur ' || i, 'reader'::public.user_role)
      ON CONFLICT (id) DO NOTHING;
    END IF;
  END LOOP;
END $$;

-- 2. INSERTION MASSIVE DU CATALOGUE (50+ LIVRES)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
SELECT title, author, category, quantity, available_quantity, status FROM (
  VALUES 
    ('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 15, 10, 'available'::book_status),
    ('1984', 'George Orwell', 'Dystopie', 10, 5, 'available'::book_status),
    ('Les Misérables', 'Victor Hugo', 'Classique', 5, 2, 'available'::book_status),
    ('Le Alchimiste', 'Paulo Coelho', 'Philosophie', 12, 12, 'available'::book_status),
    ('Dune', 'Frank Herbert', 'Science-Fiction', 7, 0, 'maintenance'::book_status),
    ('L''Étranger', 'Albert Camus', 'Philosophie', 3, 0, 'borrowed'::book_status),
    ('Sapiens', 'Yuval Noah Harari', 'Histoire', 8, 5, 'available'::book_status),
    ('Harry Potter', 'J.K. Rowling', 'Fantaisie', 20, 15, 'available'::book_status),
    ('Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantaisie', 6, 0, 'borrowed'::book_status),
    ('Fondation', 'Isaac Asimov', 'Science-Fiction', 4, 1, 'available'::book_status),
    ('Le Nom de la Rose', 'Umberto Eco', 'Mystère', 2, 2, 'available'::book_status),
    ('Germinal', 'Émile Zola', 'Classique', 5, 5, 'available'::book_status),
    ('Bel-Ami', 'Guy de Maupassant', 'Classique', 4, 4, 'available'::book_status),
    ('Madame Bovary', 'Gustave Flaubert', 'Classique', 3, 3, 'available'::book_status),
    ('Guerre et Paix', 'Léon Tolstoï', 'Classique', 2, 0, 'borrowed'::book_status),
    ('L''Appel de la Forêt', 'Jack London', 'Aventure', 5, 5, 'available'::book_status),
    ('Robinson Crusoé', 'Daniel Defoe', 'Aventure', 5, 5, 'available'::book_status),
    ('L''Île au Trésor', 'R.L. Stevenson', 'Aventure', 6, 6, 'available'::book_status),
    ('Sherlock Holmes', 'Arthur Conan Doyle', 'Policier', 10, 10, 'available'::book_status),
    ('Da Vinci Code', 'Dan Brown', 'Thriller', 8, 8, 'available'::book_status),
    -- Ajouts supplémentaires pour atteindre 50+
    ('Le Comte de Monte-Cristo', 'Alexandre Dumas', 'Aventure', 4, 4, 'available'::book_status),
    ('Les Trois Mousquetaires', 'Alexandre Dumas', 'Aventure', 4, 4, 'available'::book_status),
    ('Cyrano de Bergerac', 'Edmond Rostand', 'Théâtre', 2, 2, 'available'::book_status),
    ('L''Avare', 'Molière', 'Théâtre', 3, 3, 'available'::book_status),
    ('Don Quichotte', 'Miguel de Cervantes', 'Classique', 2, 2, 'available'::book_status),
    ('Faust', 'Goethe', 'Classique', 2, 2, 'available'::book_status),
    ('Ulysse', 'James Joyce', 'Classique', 1, 1, 'available'::book_status),
    ('Le Vieil Homme et la Mer', 'Ernest Hemingway', 'Classique', 3, 3, 'available'::book_status),
    ('Sur la Route', 'Jack Kerouac', 'Aventure', 3, 3, 'available'::book_status),
    ('La Route', 'Cormac McCarthy', 'Dystopie', 2, 2, 'available'::book_status),
    ('Moby Dick', 'Herman Melville', 'Aventure', 2, 2, 'available'::book_status),
    ('Frankenstein', 'Mary Shelley', 'Horreur', 2, 2, 'available'::book_status),
    ('Dracula', 'Bram Stoker', 'Horreur', 2, 2, 'available'::book_status),
    ('Le Portrait de Dorian Gray', 'Oscar Wilde', 'Classique', 3, 3, 'available'::book_status),
    ('Le Grand Meaulnes', 'Alain-Fournier', 'Roman', 2, 2, 'available'::book_status),
    ('La Condition Humaine', 'André Malraux', 'Politique', 2, 2, 'available'::book_status),
    ('Voyage au bout de la nuit', 'Céline', 'Classique', 2, 2, 'available'::book_status),
    ('L''écume des jours', 'Boris Vian', 'Roman', 2, 2, 'available'::book_status),
    ('Paroles', 'Jacques Prévert', 'Poésie', 5, 5, 'available'::book_status),
    ('Les Fleurs du Mal', 'Charles Baudelaire', 'Poésie', 5, 5, 'available'::book_status),
    ('Alcools', 'Guillaume Apollinaire', 'Poésie', 3, 3, 'available'::book_status),
    ('Madame Bovary', 'Gustave Flaubert', 'Classique', 3, 3, 'available'::book_status),
    ('Le Rouge et le Noir', 'Stendhal', 'Classique', 3, 3, 'available'::book_status),
    ('Candide', 'Voltaire', 'Philosophie', 5, 5, 'available'::book_status),
    ('Zadig', 'Voltaire', 'Philosophie', 3, 3, 'available'::book_status),
    ('Les Confessions', 'Jean-Jacques Rousseau', 'Philosophie', 2, 2, 'available'::book_status),
    ('De l''esprit des lois', 'Montesquieu', 'Politique', 1, 1, 'available'::book_status),
    ('Le Capital', 'Karl Marx', 'Économie', 2, 0, 'maintenance'::book_status),
    ('Savoir-Vivre', 'Baronne Staffe', 'Société', 1, 1, 'available'::book_status),
    ('Le Horla', 'Guy de Maupassant', 'Fantastique', 3, 3, 'available'::book_status),
    ('Contes cruels', 'Villiers de l''Isle-Adam', 'Fantastique', 2, 2, 'available'::book_status),
    ('Le Sphinx des glaces', 'Jules Verne', 'Aventure', 2, 2, 'available'::book_status),
    ('De la Terre à la Lune', 'Jules Verne', 'SF', 4, 4, 'available'::book_status),
    ('Le Tour du monde en 80 jours', 'Jules Verne', 'Aventure', 6, 6, 'available'::book_status),
    ('Le Captaine Fracasse', 'Théophile Gautier', 'Aventure', 2, 2, 'available'::book_status),
    ('Le Capitaine Nemo', 'Jules Verne', 'Aventure', 3, 3, 'available'::book_status),
    ('Michel Strogoff', 'Jules Verne', 'Aventure', 4, 4, 'available'::book_status),
    ('Un sac de billes', 'Joseph Joffo', 'Histoire', 5, 5, 'available'::book_status),
    ('L''enfant noir', 'Camara Laye', 'Roman', 4, 4, 'available'::book_status)
) AS v(title, author, category, quantity, available_quantity, status)
WHERE NOT EXISTS (SELECT 1 FROM public.books b WHERE b.title = v.title);

-- 3. CRÉATION DES SCÉNARIOS DE PRÊTS (RETARDS, ACTIFS, RETOURNÉS)
DO $$
DECLARE
  u1 uuid; u2 uuid; u3 uuid; u4 uuid;
  b1 uuid; b2 uuid; b3 uuid; b4 uuid;
BEGIN
  -- Récupérer quelques utilisateurs
  SELECT id INTO u1 FROM public.profiles WHERE email = 'user1@gmail.com' LIMIT 1;
  SELECT id INTO u2 FROM public.profiles WHERE email = 'user2@gmail.com' LIMIT 1;
  SELECT id INTO u3 FROM public.profiles WHERE email = 'user3@gmail.com' LIMIT 1;
  SELECT id INTO u4 FROM public.profiles WHERE email = 'mahfouf.asma@gmail.com' LIMIT 1;

  -- Récupérer quelques livres
  SELECT id INTO b1 FROM public.books WHERE title = '1984' LIMIT 1;
  SELECT id INTO b2 FROM public.books WHERE title = 'Les Misérables' LIMIT 1;
  SELECT id INTO b3 FROM public.books WHERE title = 'Le Petit Prince' LIMIT 1;
  SELECT id INTO b4 FROM public.books WHERE title = 'Dune' LIMIT 1;

  IF u1 IS NOT NULL AND b1 IS NOT NULL THEN
    -- PRÊT EN RETARD ( user1 )
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (u1, b1, now() - interval '30 days', now() - interval '15 days', 'overdue'::loan_status)
    ON CONFLICT DO NOTHING;
  END IF;

  IF u2 IS NOT NULL AND b2 IS NOT NULL THEN
    -- PRÊT EN COURS ( user2 )
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (u2, b2, now() - interval '2 days', now() + interval '12 days', 'active'::loan_status)
    ON CONFLICT DO NOTHING;
  END IF;

  IF u3 IS NOT NULL AND b3 IS NOT NULL THEN
    -- PRÊT RETOURNÉ ( user3 )
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, return_date, status)
    VALUES (u3, b3, now() - interval '10 days', now() - interval '3 days', now() - interval '4 days', 'returned'::loan_status)
    ON CONFLICT DO NOTHING;
  END IF;

  IF u4 IS NOT NULL AND b4 IS NOT NULL THEN
    -- PRÊT EN COURS ( Asma )
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (u4, b4, now() - interval '5 days', now() + interval '9 days', 'active'::loan_status)
    ON CONFLICT DO NOTHING;
  END IF;

END $$;

NOTIFY pgrst, 'reload schema';
