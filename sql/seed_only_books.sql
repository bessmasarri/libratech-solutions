-- =====================================================================
-- LIBRA TECH - SEED : CATALOGUE DE 50+ LIVRES (SEUL)
-- =====================================================================

-- 1. INSERTION DE LIVRES (SANS DOUBLONS SUR LE TITRE)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
SELECT title, author, category, quantity, available_quantity, status FROM (
  VALUES 
    -- Littérature Française
    ('Les Misérables', 'Victor Hugo', 'Classique', 5, 5, 'available'::book_status),
    ('Germinal', 'Émile Zola', 'Classique', 3, 3, 'available'::book_status),
    ('Bel-Ami', 'Guy de Maupassant', 'Classique', 4, 4, 'available'::book_status),
    ('Madame Bovary', 'Gustave Flaubert', 'Classique', 3, 3, 'available'::book_status),
    ('Le Rouge et le Noir', 'Stendhal', 'Classique', 2, 2, 'available'::book_status),
    ('L''Étranger', 'Albert Camus', 'Philosophie', 4, 4, 'available'::book_status),
    ('La Peste', 'Albert Camus', 'Philosophie', 3, 3, 'available'::book_status),
    ('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 10, 10, 'available'::book_status),
    ('Cyrano de Bergerac', 'Edmond Rostand', 'Théâtre', 2, 2, 'available'::book_status),
    ('L''Avare', 'Molière', 'Théâtre', 5, 5, 'available'::book_status),
    
    -- Science-Fiction & Fantaisie
    ('1984', 'George Orwell', 'Dystopie', 6, 6, 'available'::book_status),
    ('Le Meilleur des Mondes', 'Aldous Huxley', 'Dystopie', 4, 4, 'available'::book_status),
    ('Fahrenheit 451', 'Ray Bradbury', 'Dystopie', 3, 3, 'available'::book_status),
    ('Dune', 'Frank Herbert', 'Science-Fiction', 5, 5, 'available'::book_status),
    ('Fondation', 'Isaac Asimov', 'Science-Fiction', 3, 3, 'available'::book_status),
    ('Neuromancien', 'William Gibson', 'Cyberpunk', 2, 2, 'available'::book_status),
    ('Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantaisie', 10, 10, 'available'::book_status),
    ('Le Hobbit', 'J.R.R. Tolkien', 'Fantaisie', 5, 5, 'available'::book_status),
    ('Harry Potter à l''école des sorciers', 'J.K. Rowling', 'Fantaisie', 15, 15, 'available'::book_status),
    ('Le Trône de Fer', 'George R.R. Martin', 'Fantaisie', 8, 8, 'available'::book_status),
    
    -- Thriller & Policier
    ('Le Silence des Agneaux', 'Thomas Harris', 'Thriller', 3, 3, 'available'::book_status),
    ('Sherlock Holmes', 'Arthur Conan Doyle', 'Policier', 12, 12, 'available'::book_status),
    ('Dix Petits Nègres', 'Agatha Christie', 'Policier', 7, 7, 'available'::book_status),
    ('Le Crime de l''Orient-Express', 'Agatha Christie', 'Policier', 5, 5, 'available'::book_status),
    ('Da Vinci Code', 'Dan Brown', 'Thriller', 10, 10, 'available'::book_status),
    ('Millénium', 'Stieg Larsson', 'Thriller', 6, 6, 'available'::book_status),
    
    -- Horreur
    ('Shining', 'Stephen King', 'Horreur', 4, 4, 'available'::book_status),
    ('Ça', 'Stephen King', 'Horreur', 3, 3, 'available'::book_status),
    ('Frankenstein', 'Mary Shelley', 'Horreur', 2, 2, 'available'::book_status),
    ('Dracula', 'Bram Stoker', 'Horreur', 2, 2, 'available'::book_status),
    
    -- Développement Personnel & Psychologie
    ('Sapiens', 'Yuval Noah Harari', 'Histoire', 8, 8, 'available'::book_status),
    ('Homo Deus', 'Yuval Noah Harari', 'Histoire', 5, 5, 'available'::book_status),
    ('Le Alchimiste', 'Paulo Coelho', 'Philosophie', 15, 15, 'available'::book_status),
    ('Influence et Manipulation', 'Robert Cialdini', 'Psychologie', 4, 4, 'available'::book_status),
    ('Le Pouvoir du Moment Présent', 'Eckhart Tolle', 'Spiritualité', 6, 6, 'available'::book_status),
    
    -- Autres
    ('L''Art de la Guerre', 'Sun Tzu', 'Stratégie', 10, 10, 'available'::book_status),
    ('Le Prince', 'Machiavel', 'Politique', 5, 5, 'available'::book_status),
    ('Don Quichotte', 'Miguel de Cervantes', 'Classique', 2, 2, 'available'::book_status),
    ('Ulysse', 'James Joyce', 'Classique', 1, 1, 'available'::book_status),
    ('Moby Dick', 'Herman Melville', 'Aventure', 2, 2, 'available'::book_status),
    ('Gatsby le Magnifique', 'F. Scott Fitzgerald', 'Drame', 4, 4, 'available'::book_status),
    ('Sur la Route', 'Jack Kerouac', 'Aventure', 3, 3, 'available'::book_status),
    ('L''Appel de la Forêt', 'Jack London', 'Aventure', 5, 5, 'available'::book_status),
    ('Vingt mille lieues sous les mers', 'Jules Verne', 'Aventure', 8, 8, 'available'::book_status),
    ('Le Comte de Monte-Cristo', 'Alexandre Dumas', 'Aventure', 6, 6, 'available'::book_status),
    ('Les Trois Mousquetaires', 'Alexandre Dumas', 'Aventure', 7, 7, 'available'::book_status),
    ('Robinson Crusoé', 'Daniel Defoe', 'Aventure', 5, 5, 'available'::book_status),
    ('L''Île au Trésor', 'R.L. Stevenson', 'Aventure', 6, 6, 'available'::book_status),
    ('Peter Pan', 'J.M. Barrie', 'Jeunesse', 8, 8, 'available'::book_status),
    ('Alice au Pays des Merveilles', 'Lewis Carroll', 'Jeunesse', 10, 10, 'available'::book_status),
    ('Le Journal d''Anne Frank', 'Anne Frank', 'Histoire', 15, 15, 'available'::book_status)
) AS v(title, author, category, quantity, available_quantity, status)
WHERE NOT EXISTS (SELECT 1 FROM public.books b WHERE b.title = v.title);

-- 2. RELOAD API
NOTIFY pgrst, 'reload schema';
