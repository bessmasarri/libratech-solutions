-- =====================================================================
-- LIBRA TECH - MEGA SEED SANS BOUCLE (V4 - CLEAN CODE)
-- =====================================================================

-- 1. PRÉ-REQUIS : SÉCURISATION DU SCHÉMA
DO $$ BEGIN
    ALTER TABLE public.profiles ADD CONSTRAINT profiles_email_key UNIQUE (email);
EXCEPTION WHEN others THEN NULL;
END $$;

-- 2. INSERTION DE 50+ LIVRES (SET-BASED)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
VALUES 
  ('Les Misérables', 'Victor Hugo', 'Classique', 5, 2, 'available'),
  ('L''Étranger', 'Albert Camus', 'Philosophie', 3, 0, 'borrowed'),
  ('1984', 'George Orwell', 'Dystopie', 10, 8, 'available'),
  ('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 15, 10, 'available'),
  ('Fondation', 'Isaac Asimov', 'Science-Fiction', 4, 1, 'available'),
  ('Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantaisie', 6, 0, 'borrowed'),
  ('Le Nom de la Rose', 'Umberto Eco', 'Mystère', 2, 2, 'available'),
  ('Sapiens', 'Yuval Noah Harari', 'Histoire', 8, 5, 'available'),
  ('Le Alchimiste', 'Paulo Coelho', 'Conte', 12, 12, 'available'),
  ('Dune', 'Frank Herbert', 'Science-Fiction', 7, 0, 'maintenance'),
  ('Harry Potter à l''école des sorciers', 'J.K. Rowling', 'Fantaisie', 20, 15, 'available'),
  ('Le Code Da Vinci', 'Dan Brown', 'Thriller', 5, 5, 'available'),
  ('Sherlock Holmes', 'Arthur Conan Doyle', 'Policier', 10, 3, 'available'),
  ('Guerre et Paix', 'Léon Tolstoï', 'Classique', 2, 0, 'borrowed'),
  ('L''Odyssée', 'Homère', 'Mythologie', 4, 4, 'available'),
  ('L''Iliade', 'Homère', 'Mythologie', 4, 4, 'available'),
  ('Le Rouge et le Noir', 'Stendhal', 'Classique', 3, 3, 'available'),
  ('Madame Bovary', 'Gustave Flaubert', 'Classique', 3, 3, 'available'),
  ('Germinal', 'Émile Zola', 'Classique', 5, 5, 'available'),
  ('Bel-Ami', 'Guy de Maupassant', 'Classique', 4, 4, 'available'),
  ('Le Père Goriot', 'Honoré de Balzac', 'Classique', 3, 3, 'available'),
  ('Cyrano de Bergerac', 'Edmond Rostand', 'Théâtre', 6, 6, 'available'),
  ('L''Avare', 'Molière', 'Théâtre', 8, 8, 'available'),
  ('Le Cid', 'Corneille', 'Théâtre', 5, 5, 'available'),
  ('Candide', 'Voltaire', 'Philosophie', 10, 10, 'available'),
  ('Zadig', 'Voltaire', 'Philosophie', 5, 5, 'available'),
  ('Les Confessions', 'J.J. Rousseau', 'Philosophie', 2, 2, 'available'),
  ('Le Capital', 'Karl Marx', 'Économie', 2, 0, 'maintenance'),
  ('L''Art de la Guerre', 'Sun Tzu', 'Stratégie', 15, 15, 'available'),
  ('Le Prince', 'Machiavel', 'Politique', 5, 5, 'available'),
  ('Le Deuxième Sexe', 'Simone de Beauvoir', 'Sociologie', 3, 3, 'available'),
  ('Tristes Tropiques', 'Claude Lévi-Strauss', 'Anthropologie', 2, 2, 'available'),
  ('La Peste', 'Albert Camus', 'Philosophie', 6, 6, 'available'),
  ('L''Écume des Jours', 'Boris Vian', 'Surréalisme', 4, 4, 'available'),
  ('Paroles', 'Jacques Prévert', 'Poésie', 10, 10, 'available'),
  ('Les Fleurs du Mal', 'Charles Baudelaire', 'Poésie', 8, 8, 'available'),
  ('Alcools', 'Guillaume Apollinaire', 'Poésie', 5, 5, 'available'),
  ('Le Horla', 'Guy de Maupassant', 'Horreur', 6, 6, 'available'),
  ('Dracula', 'Bram Stoker', 'Horreur', 4, 4, 'available'),
  ('Frankenstein', 'Mary Shelley', 'Horreur', 4, 4, 'available'),
  ('Le Signal', 'Maxime Chattam', 'Horreur', 3, 3, 'available'),
  ('L''Outsider', 'Stephen King', 'Thriller', 5, 5, 'available'),
  ('La Ligne Verte', 'Stephen King', 'Drame', 6, 6, 'available'),
  ('Shining', 'Stephen King', 'Horreur', 5, 5, 'available'),
  ('Ça', 'Stephen King', 'Horreur', 4, 4, 'available'),
  ('Le Hobbit', 'J.R.R. Tolkien', 'Fantaisie', 10, 10, 'available'),
  ('Le Silmarillion', 'J.R.R. Tolkien', 'Fantaisie', 3, 3, 'available'),
  ('Contes de la Bécasse', 'Guy de Maupassant', 'Nouvelles', 5, 5, 'available'),
  ('Le Grand Meaulnes', 'Alain-Fournier', 'Roman', 4, 4, 'available'),
  ('L''Assommoir', 'Émile Zola', 'Naturalisme', 5, 5, 'available'),
  ('Au Bonheur des Dames', 'Émile Zola', 'Naturalisme', 5, 5, 'available'),
  ('La Bête Humaine', 'Émile Zola', 'Naturalisme', 4, 4, 'available'),
  ('Nana', 'Émile Zola', 'Naturalisme', 4, 4, 'available')
ON CONFLICT (title) DO NOTHING;

-- 3. INSERTION DE 30 UTILISATEURS (GÉNÉRATION EN UNE SEULE COMMANDE)
INSERT INTO public.profiles (id, email, full_name, role)
SELECT 
    gen_random_uuid(), 
    'user' || s || '@gmail.com', 
    'Utilisateur ' || s, 
    'reader'
FROM generate_series(1, 30) AS s
ON CONFLICT (email) DO NOTHING;

-- 4. SCÉNARIOS D'EMPRUNTS (COMPLEXE MAIS PROPRE)
WITH target_users AS (
    SELECT id, ROW_NUMBER() OVER() as rn FROM public.profiles WHERE role = 'reader' LIMIT 15
),
target_books AS (
    SELECT id, ROW_NUMBER() OVER() as rn FROM public.books WHERE status = 'available' LIMIT 15
)
INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status, return_date)
SELECT 
    u.id, 
    b.id,
    CASE 
        WHEN u.rn <= 5 THEN now() - interval '20 days'
        WHEN u.rn <= 10 THEN now() - interval '2 days'
        ELSE now() - interval '30 days'
    END,
    CASE 
        WHEN u.rn <= 5 THEN now() - interval '5 days'
        WHEN u.rn <= 10 THEN now() + interval '12 days'
        ELSE now() - interval '15 days'
    END,
    CASE 
        WHEN u.rn <= 5 THEN 'overdue'::loan_status
        WHEN u.rn <= 10 THEN 'active'::loan_status
        ELSE 'returned'::loan_status
    END,
    CASE 
        WHEN u.rn > 10 THEN now() - interval '10 days'
        ELSE NULL
    END
FROM target_users u
JOIN target_books b ON u.rn = b.rn;

NOTIFY pgrst, 'reload schema';
