-- =====================================================================
-- LIBRA TECH - SEED DATA (BOOKS)
-- =====================================================================

-- 1. NETTOYAGE (Optionnel, au cas où vous voulez juste les livres)
-- DELETE FROM public.books;

-- 2. INSERTION DE 50 LIVRES DIVERS
INSERT INTO public.books (title, author, category, description, quantity, available_quantity) VALUES
('Les Misérables', 'Victor Hugo', 'Classique', 'Une fresque sociale du XIXe siècle.', 5, 2),
('1984', 'George Orwell', 'Dystopie', 'Big Brother vous surveille.', 8, 0), -- Indisponible
('Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 'Un conte philosophique universel.', 12, 12),
('L''Étranger', 'Albert Camus', 'Philosophie', 'Meursault, un homme indifférent.', 6, 5),
('Gatsby le Magnifique', 'F. Scott Fitzgerald', 'Roman', 'La décadence des années folles.', 4, 1),
('Dune', 'Frank Herbert', 'Science-Fiction', 'L''épopée de Paul Atréides sur Arrakis.', 10, 0), -- Indisponible
('Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantasy', 'La quête pour détruire l''Anneau Unique.', 7, 7),
('Harry Potter à l''école des sorciers', 'J.K. Rowling', 'Fantastique', 'Le début des aventures d''un jeune sorcier.', 15, 8),
('L''Alchimiste', 'Paulo Coelho', 'Conte', 'Un voyage spirituel vers ses rêves.', 9, 9),
('Sherlock Holmes : Une étude en rouge', 'Arthur Conan Doyle', 'Policier', 'La première enquête de Sherlock Holmes.', 5, 3),
('Le Rouge et le Noir', 'Stendhal', 'Classique', 'L''ambition de Julien Sorel.', 4, 4),
('Madame Bovary', 'Gustave Flaubert', 'Classique', 'Le destin tragique d''Emma Bovary.', 6, 2),
('Fahrenheit 451', 'Ray Bradbury', 'Dystopie', 'Une société qui brûle les livres.', 5, 0), -- Indisponible
('Le Meilleur des mondes', 'Aldous Huxley', 'Science-Fiction', 'Une utopie terrifiante.', 6, 6),
('Germinal', 'Émile Zola', 'Naturalisme', 'La lutte des mineurs dans le Nord.', 8, 4),
('Bel-Ami', 'Guy de Maupassant', 'Roman', 'L''ascension sociale par les femmes.', 5, 5),
('Dracula', 'Bram Stoker', 'Horreur', 'Le plus célèbre des vampires.', 4, 1),
('Frankenstein', 'Mary Shelley', 'Horreur', 'Le savant et sa créature.', 3, 3),
('Moby Dick', 'Herman Melville', 'Aventure', 'La chasse à la baleine blanche.', 2, 0), -- Indisponible
('Don Quichotte', 'Miguel de Cervantes', 'Classique', 'Le chevalier à la triste figure.', 4, 4),
('Crime et Châtiment', 'Fiodor Dostoïevski', 'Philosophie', 'Le dilemme moral de Raskolnikov.', 5, 2),
('L''Odyssée', 'Homère', 'Épopée', 'Le long retour d''Ulysse à Ithaque.', 6, 6),
('L''Iliade', 'Homère', 'Épopée', 'La guerre de Troie et la colère d''Achille.', 6, 5),
('Le Portrait de Dorian Gray', 'Oscar Wilde', 'Roman', 'La beauté éternelle et la corruption de l''âme.', 5, 0), -- Indisponible
('Les Fleurs du Mal', 'Charles Baudelaire', 'Poésie', 'Spleen et Idéal.', 4, 4),
('Candide', 'Voltaire', 'Conte Philosophique', 'Tout est pour le mieux dans le meilleur des mondes.', 7, 7),
('L''Assommoir', 'Émile Zola', 'Naturalisme', 'Les ravages de l''alcool dans la classe ouvrière.', 5, 1),
('La Peste', 'Albert Camus', 'Philosophie', 'La chronique d''une ville en quarantaine.', 8, 8),
('Voyage au centre de la Terre', 'Jules Verne', 'Aventure', 'Une expédition fantastique.', 5, 3),
('Vingt mille lieues sous les mers', 'Jules Verne', 'Aventure', 'Le capitaine Nemo et le Nautilus.', 5, 0), -- Indisponible
('Le Tour du monde en 80 jours', 'Jules Verne', 'Aventure', 'Le pari de Phileas Fogg.', 6, 6),
('Les Trois Mousquetaires', 'Alexandre Dumas', 'Aventure', 'Un pour tous, tous pour un !', 10, 5),
('Le Comte de Monte-Cristo', 'Alexandre Dumas', 'Aventure', 'Une vengeance implacable.', 8, 2),
('Notre-Dame de Paris', 'Victor Hugo', 'Classique', 'Esmeralda et Quasimodo.', 5, 5),
('Un sac de billes', 'Joseph Joffo', 'Autobiographie', 'Deux enfants juifs dans la France occupée.', 6, 6),
('La Gloire de mon père', 'Marcel Pagnol', 'Souvenirs', 'Les vacances en Provence.', 4, 4),
('Le Château de ma mère', 'Marcel Pagnol', 'Souvenirs', 'La suite des souvenirs d''enfance.', 4, 4),
('Au bonheur des dames', 'Émile Zola', 'Roman', 'La naissance des grands magasins.', 5, 2),
('L''Insoutenable Légèreté de l''être', 'Milan Kundera', 'Philosophie', 'Amours et destinées à Prague.', 3, 0), -- Indisponible
('Le Nom de la rose', 'Umberto Eco', 'Policier Historique', 'Meurtres dans une abbaye médiévale.', 4, 4),
('Le Parfum', 'Patrick Süskind', 'Roman', 'L''histoire d''un meurtrier au nez absolu.', 5, 5),
('Jane Eyre', 'Charlotte Brontë', 'Classique', 'Le destin d''une gouvernante indépendante.', 6, 3),
('Les Hauts de Hurlevent', 'Emily Brontë', 'Classique', 'Une passion dévastatrice.', 4, 0), -- Indisponible
('Orgueil et Préjugés', 'Jane Austen', 'Roman', 'Elizabeth Bennet et Mr Darcy.', 8, 8),
('Robinson Crusoé', 'Daniel Defoe', 'Aventure', 'Seul sur une île déserte.', 5, 5),
('Guerre et Paix', 'Léon Tolstoï', 'Classique', 'Le destin de l''Empire russe.', 3, 1),
('Les Liaisons dangereuses', 'Choderlos de Laclos', 'Épistolaire', 'Jeux de séduction cruels.', 4, 4),
('La Chartreuse de Parme', 'Stendhal', 'Classique', 'Fabrice del Dongo en Italie.', 3, 0), -- Indisponible
('Le vieil homme et la mer', 'Ernest Hemingway', 'Roman', 'Le combat épique contre un marlin.', 5, 5),
('Sur la route', 'Jack Kerouac', 'Beat Generation', 'La liberté à travers les États-Unis.', 4, 2);
