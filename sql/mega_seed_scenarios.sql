-- =====================================================================
-- LIBRA TECH - MEGA SEED (30 USERS, 50+ BOOKS, DIVERSE LOANS)
-- =====================================================================

-- 1. CLEANUP (Optionnel - décommentez si vous voulez repartir de zéro)
-- DELETE FROM public.loans;
-- DELETE FROM public.books;
-- DELETE FROM public.profiles WHERE role = 'reader';

-- 2. INSERTION DE 50+ LIVRES (DIVERS CATÉGORIES ET ÉTATS)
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
ON CONFLICT DO NOTHING;

-- 3. INSERTION DE 30 UTILISATEURS (LECTEURS)
-- Note: Les UUID sont nécessaires pour les clés étrangères. 
-- Pour que le login fonctionne, ces utilisateurs doivent être créés via l'API Auth de Supabase.
-- Ce script insère les PROFILS pour que l'interface admin puisse les lister.

DO $$
DECLARE
  uid uuid;
  i integer;
BEGIN
  FOR i IN 1..30 LOOP
    uid := uuid_generate_v4();
    INSERT INTO public.profiles (id, email, full_name, role)
    VALUES (uid, 'user' || i || '@gmail.com', 'Utilisateur ' || i, 'reader')
    ON CONFLICT (email) DO NOTHING;
  END LOOP;
END $$;

-- 4. CRÉATION DE SCÉNARIOS D'EMPRUNTS (ALÉATOIRES)
DO $$
DECLARE
  user_rec RECORD;
  book_rec RECORD;
  i integer := 0;
BEGIN
  -- On prend quelques utilisateurs au hasard pour créer des emprunts
  FOR user_rec IN (SELECT id FROM public.profiles WHERE role = 'reader' LIMIT 15) LOOP
    i := i + 1;
    -- Trouver un livre disponible
    SELECT id INTO book_rec FROM public.books WHERE available_quantity > 0 ORDER BY random() LIMIT 1;
    
    IF book_rec IS NOT NULL THEN
      -- Scénario 1: Emprunt en retard (les 5 premiers)
      IF i <= 5 THEN
        INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
        VALUES (user_rec.id, book_rec.id, now() - interval '20 days', now() - interval '5 days', 'overdue'::loan_status);
        
        UPDATE public.books SET available_quantity = available_quantity - 1, status = 'borrowed' WHERE id = book_rec.id;
      
      -- Scénario 2: Emprunt actif (les 5 suivants)
      ELSIF i <= 10 THEN
        INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
        VALUES (user_rec.id, book_rec.id, now() - interval '2 days', now() + interval '12 days', 'active'::loan_status);
        
        UPDATE public.books SET available_quantity = available_quantity - 1, status = 'borrowed' WHERE id = book_rec.id;
        
      -- Scénario 3: Déjà rendu (les 5 derniers)
      ELSE
        INSERT INTO public.loans (user_id, book_id, loan_date, due_date, return_date, status)
        VALUES (user_rec.id, book_rec.id, now() - interval '30 days', now() - interval '16 days', now() - interval '20 days', 'returned'::loan_status);
      END IF;
    END IF;
  END LOOP;
END $$;

-- 5. RELOAD API
NOTIFY pgrst, 'reload schema';
