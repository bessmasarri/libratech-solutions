-- =====================================================================
-- LIBRA TECH - MEGA SEED ROBUSTE (V3)
-- =====================================================================

-- 1. PRÉ-REQUIS : SÉCURISATION DU SCHÉMA
DO $$ BEGIN
    ALTER TABLE public.profiles ADD CONSTRAINT profiles_email_key UNIQUE (email);
EXCEPTION WHEN others THEN 
    RAISE NOTICE 'La contrainte d''email existe déjà ou n''a pas pu être créée.';
END $$;

-- 2. INSERTION DE 50+ LIVRES (AVEC LOGIQUE DE PROTECTION)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
VALUES 
  ('Les Misérables', 'Victor Hugo', 'Classique', 5, 2, 'available'::book_status),
  ('L''Étranger', 'Albert Camus', 'Philosophie', 3, 0, 'borrowed'::book_status),
  ('1984', 'George Orwell', 'Dystopie', 10, 8, 'available'::book_status),
  ('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 15, 10, 'available'::book_status),
  ('Fondation', 'Isaac Asimov', 'Science-Fiction', 4, 1, 'available'::book_status),
  ('Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantaisie', 6, 0, 'borrowed'::book_status),
  ('Le Nom de la Rose', 'Umberto Eco', 'Mystère', 2, 2, 'available'::book_status),
  ('Sapiens', 'Yuval Noah Harari', 'Histoire', 8, 5, 'available'::book_status),
  ('Le Alchimiste', 'Paulo Coelho', 'Conte', 12, 12, 'available'::book_status),
  ('Dune', 'Frank Herbert', 'Science-Fiction', 7, 0, 'maintenance'::book_status),
  ('Harry Potter à l''école des sorciers', 'J.K. Rowling', 'Fantaisie', 20, 15, 'available'::book_status),
  ('Le Code Da Vinci', 'Dan Brown', 'Thriller', 5, 5, 'available'::book_status),
  ('Sherlock Holmes', 'Arthur Conan Doyle', 'Policier', 10, 3, 'available'::book_status),
  ('Guerre et Paix', 'Léon Tolstoï', 'Classique', 2, 0, 'borrowed'::book_status),
  ('L''Odyssée', 'Homère', 'Mythologie', 4, 4, 'available'::book_status),
  ('L''Iliade', 'Homère', 'Mythologie', 4, 4, 'available'::book_status),
  ('Le Rouge et le Noir', 'Stendhal', 'Classique', 3, 3, 'available'::book_status),
  ('Madame Bovary', 'Gustave Flaubert', 'Classique', 3, 3, 'available'::book_status),
  ('Germinal', 'Émile Zola', 'Classique', 5, 5, 'available'::book_status),
  ('Bel-Ami', 'Guy de Maupassant', 'Classique', 4, 4, 'available'::book_status),
  ('Le Père Goriot', 'Honoré de Balzac', 'Classique', 3, 3, 'available'::book_status),
  ('Cyrano de Bergerac', 'Edmond Rostand', 'Théâtre', 6, 6, 'available'::book_status),
  ('L''Avare', 'Molière', 'Théâtre', 8, 8, 'available'::book_status),
  ('Le Cid', 'Corneille', 'Théâtre', 5, 5, 'available'::book_status),
  ('Candide', 'Voltaire', 'Philosophie', 10, 10, 'available'::book_status),
  ('Zadig', 'Voltaire', 'Philosophie', 5, 5, 'available'::book_status),
  ('Les Confessions', 'J.J. Rousseau', 'Philosophie', 2, 2, 'available'::book_status),
  ('Le Capital', 'Karl Marx', 'Économie', 2, 0, 'maintenance'::book_status),
  ('L''Art de la Guerre', 'Sun Tzu', 'Stratégie', 15, 15, 'available'::book_status),
  ('Le Prince', 'Machiavel', 'Politique', 5, 5, 'available'::book_status),
  ('Le Deuxième Sexe', 'Simone de Beauvoir', 'Sociologie', 3, 3, 'available'::book_status),
  ('Tristes Tropiques', 'Claude Lévi-Strauss', 'Anthropologie', 2, 2, 'available'::book_status),
  ('La Peste', 'Albert Camus', 'Philosophie', 6, 6, 'available'::book_status),
  ('L''Écume des Jours', 'Boris Vian', 'Surréalisme', 4, 4, 'available'::book_status),
  ('Paroles', 'Jacques Prévert', 'Poésie', 10, 10, 'available'::book_status),
  ('Les Fleurs du Mal', 'Charles Baudelaire', 'Poésie', 8, 8, 'available'::book_status),
  ('Alcools', 'Guillaume Apollinaire', 'Poésie', 5, 5, 'available'::book_status),
  ('Le Horla', 'Guy de Maupassant', 'Horreur', 6, 6, 'available'::book_status),
  ('Dracula', 'Bram Stoker', 'Horreur', 4, 4, 'available'::book_status),
  ('Frankenstein', 'Mary Shelley', 'Horreur', 4, 4, 'available'::book_status),
  ('Le Signal', 'Maxime Chattam', 'Horreur', 3, 3, 'available'::book_status),
  ('L''Outsider', 'Stephen King', 'Thriller', 5, 5, 'available'::book_status),
  ('La Ligne Verte', 'Stephen King', 'Drame', 6, 6, 'available'::book_status),
  ('Shining', 'Stephen King', 'Horreur', 5, 5, 'available'::book_status),
  ('Ça', 'Stephen King', 'Horreur', 4, 4, 'available'::book_status),
  ('Le Hobbit', 'J.R.R. Tolkien', 'Fantaisie', 10, 10, 'available'::book_status),
  ('Le Silmarillion', 'J.R.R. Tolkien', 'Fantaisie', 3, 3, 'available'::book_status),
  ('Contes de la Bécasse', 'Guy de Maupassant', 'Nouvelles', 5, 5, 'available'::book_status),
  ('Le Grand Meaulnes', 'Alain-Fournier', 'Roman', 4, 4, 'available'::book_status),
  ('L''Assommoir', 'Émile Zola', 'Naturalisme', 5, 5, 'available'::book_status),
  ('Au Bonheur des Dames', 'Émile Zola', 'Naturalisme', 5, 5, 'available'::book_status),
  ('La Bête Humaine', 'Émile Zola', 'Naturalisme', 4, 4, 'available'::book_status),
  ('Nana', 'Émile Zola', 'Naturalisme', 4, 4, 'available'::book_status)
ON CONFLICT (title) DO NOTHING;

-- 3. INSERTION DE 30 UTILISATEURS (LOGIQUE SAFE SANS ON CONFLICT)
DO $$
DECLARE
  target_email text;
  i integer;
BEGIN
  FOR i IN 1..30 LOOP
    target_email := 'user' || i || '@gmail.com';
    -- On vérifie manuellement si l'email existe déjà dans profiles
    IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE email = target_email) THEN
      -- On utilise un UUID aléatoire, notez que ces users ne pourront pas loguer sans auth.users
      -- mais l'interface admin pourra les voir.
      INSERT INTO public.profiles (id, email, full_name, role)
      VALUES (gen_random_uuid(), target_email, 'Utilisateur ' || i, 'reader');
    END IF;
  END LOOP;
END $$;


-- 4. SCÉNARIOS D'EMPRUNTS ALÉATOIRES
DO $$
DECLARE
  u_id uuid;
  b_id uuid;
  i integer := 0;
BEGIN
  FOR u_id IN (SELECT id FROM public.profiles WHERE role = 'reader' LIMIT 20) LOOP
    i := i + 1;
    -- Sélectionner un livre disponible au hasard
    SELECT id INTO b_id FROM public.books WHERE status = 'available' ORDER BY random() LIMIT 1;
    
    IF b_id IS NOT NULL THEN
      -- 5 Retards
      IF i <= 5 THEN
        INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
        VALUES (u_id, b_id, now() - interval '20 days', now() - interval '5 days', 'overdue');
      -- 5 Actifs
      ELSIF i <= 10 THEN
        INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
        VALUES (u_id, b_id, now() - interval '2 days', now() + interval '12 days', 'active');
      -- 5 Rendus
      ELSIF i <= 15 THEN
        INSERT INTO public.loans (user_id, book_id, loan_date, due_date, return_date, status)
        VALUES (u_id, b_id, now() - interval '30 days', now() - interval '15 days', now() - interval '10 days', 'returned');
      END IF;
    END IF;
  END LOOP;
END $$;

NOTIFY pgrst, 'reload schema';
