-- =====================================================================
-- LIBRA TECH - MEGA SEED ULTIME (V5 - ZERO DEPENDANCE)
-- =====================================================================

-- 1. INSERTION DE LIVRES (SÉCURISÉE SANS ON CONFLICT)
-- On utilise une table temporaire pour faire un merge propre sans erreurs
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
SELECT title, author, category, quantity, available_quantity, status FROM (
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
) AS v(title, author, category, quantity, available_quantity, status)
WHERE NOT EXISTS (SELECT 1 FROM public.books b WHERE b.title = v.title);

-- 2. INSERTION DE 30 UTILISATEURS (SÉCURISÉE SANS ON CONFLICT)
INSERT INTO public.profiles (id, email, full_name, role)
SELECT 
    gen_random_uuid(), 
    'user' || s || '@gmail.com', 
    'Utilisateur ' || s, 
    'reader'
FROM generate_series(1, 30) AS s
WHERE NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.email = 'user' || s || '@gmail.com');

-- 3. SCÉNARIOS D'EMPRUNTS (CTE PROPRE ET ROBUSTE)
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

-- 4. RELOAD API
NOTIFY pgrst, 'reload schema';
