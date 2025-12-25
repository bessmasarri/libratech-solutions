-- 3. SEED DATA (Advanced)
-- Run this LAST to fill the database with Users, Books, and Loans.

-- Enable pgcrypto for password hashing
create extension if not exists "pgcrypto";

-- A. CLEANUP
delete from public.loans;
delete from public.books;
delete from public.profiles;
-- Warning: We try to clean auth.users for these specific demo emails to avoid conflicts
delete from auth.users where email in ('lecteur@test.com', 'admin@test.com', 'super@test.com');

-- B. INSERT USERS (Auth + Profiles)
-- Password for everyone is: 123456

-- 1. Lecteur (Sara)
INSERT INTO auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
VALUES (
  'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', -- Fixed UUID
  '00000000-0000-0000-0000-000000000000',
  'authenticated',
  'authenticated',
  'lecteur@test.com',
  crypt('123456', gen_salt('bf')), -- Password: 123456
  now(), -- Auto-confirm
  '{"provider":"email","providers":["email"]}',
  '{"full_name":"Sara Lecteur","role":"reader"}',
  now(), now()
);

-- 2. Admin (Thomas)
INSERT INTO auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
VALUES (
  'b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22',
  '00000000-0000-0000-0000-000000000000',
  'authenticated',
  'authenticated',
  'admin@test.com',
  crypt('123456', gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}',
  '{"full_name":"Thomas Responsable","role":"admin"}',
  now(), now()
);

-- 3. Supervisor (Jeanne)
INSERT INTO auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
VALUES (
  'c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a33',
  '00000000-0000-0000-0000-000000000000',
  'authenticated',
  'authenticated',
  'super@test.com',
  crypt('123456', gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}',
  '{"full_name":"Jeanne Superviseur","role":"supervisor"}',
  now(), now()
);

-- Note: The trigger might fail if it runs before we finish, so we manually ensure profiles exist/are correct.
-- The trigger IS needed for new signups, but for seed we can force insert/update to be sure.
INSERT INTO public.profiles (id, email, full_name, role) VALUES 
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'lecteur@test.com', 'Sara Lecteur', 'reader'),
('b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'admin@test.com', 'Thomas Responsable', 'admin'),
('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'super@test.com', 'Jeanne Superviseur', 'supervisor')
ON CONFLICT (id) DO UPDATE SET role = EXCLUDED.role;


-- C. INSERT BOOKS (0 Images - 30 Books)
INSERT INTO public.books (id, title, author, category, description, cover_url, quantity, available_quantity) VALUES
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b01', 'Les Misérables', 'Victor Hugo', 'Classique', 'Une fresque sociale.', NULL, 5, 4), -- 1 borrowed
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b02', 'Le Petit Prince', 'Antoine de Saint-Exupéry', 'Jeunesse', 'Le renard et la rose.', NULL, 10, 10),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b03', '1984', 'George Orwell', 'SF', 'Big Brother vous regarde.', NULL, 6, 0), -- Out of stock (all borrowed or lost)
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b04', 'L''Étranger', 'Albert Camus', 'Philosophie', 'Aujourd''hui, maman est morte.', NULL, 7, 6), -- 1 borrowed
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b05', 'Gatsby le Magnifique', 'F. Scott Fitzgerald', 'Roman', 'La lumière verte.', NULL, 5, 5),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b06', 'Dune', 'Frank Herbert', 'SF', 'La planète des sables.', NULL, 8, 8),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b07', 'Harry Potter', 'J.K. Rowling', 'Fantastique', 'Le survivant.', NULL, 12, 0),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b08', 'Le Seigneur des Anneaux', 'J.R.R. Tolkien', 'Fantasy', 'Mon précieux.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b09', 'L''Alchimiste', 'Paulo Coelho', 'Roman', 'Maktub.', NULL, 8, 8),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b10', 'Sherlock Holmes', 'Conan Doyle', 'Policier', 'Élémentaire.', NULL, 5, 5),
-- [Adding more basic entries to reach ~30 visually]
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b11', 'Dracula', 'Bram Stoker', 'Horreur', 'Le sang est la vie.', NULL, 3, 3),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b12', 'Frankenstein', 'Mary Shelley', 'Horreur', 'C''est vivant !', NULL, 3, 3),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b13', 'Moby Dick', 'Herman Melville', 'Aventure', 'Appelez-moi Ismaël.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b14', 'Don Quichotte', 'Cervantes', 'Classique', 'Les géants.', NULL, 2, 2),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b15', 'Madame Bovary', 'Flaubert', 'Classique', 'Le poison.', NULL, 5, 5),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b16', 'Germinal', 'Zola', 'Classique', 'La grève.', NULL, 6, 6),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b17', 'La Peste', 'Camus', 'Philosophie', 'Les rats.', NULL, 5, 5),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b18', 'Bel-Ami', 'Maupassant', 'Classique', 'L''arrogance.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b19', 'L''Odyssée', 'Homère', 'Mythologie', 'Le retour.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b20', 'L''Iliade', 'Homère', 'Mythologie', 'La colère d''Achille.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b21', 'Fahrenheit 451', 'Bradbury', 'SF', '451 degrés.', NULL, 5, 5),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b22', 'Fondation', 'Asimov', 'SF', 'Psychohistoire.', NULL, 6, 6),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b23', 'Le Meilleur des mondes', 'Huxley', 'SF', 'Soma.', NULL, 5, 5),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b24', 'Voyage au centre de la Terre', 'Jules Verne', 'Aventure', 'Le volcan.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b25', 'Vingt mille lieues sous les mers', 'Jules Verne', 'Aventure', 'Nemo.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b26', 'Le Tour du monde en 80 jours', 'Jules Verne', 'Aventure', 'Phileas Fogg.', NULL, 4, 4),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b27', 'Les Trois Mousquetaires', 'Dumas', 'Aventure', 'Un pour tous.', NULL, 6, 6),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b28', 'Le Rouge et le Noir', 'Stendhal', 'Classique', 'Amour et mort.', NULL, 3, 3),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b29', 'La Chartreuse de Parme', 'Stendhal', 'Classique', 'Fabrice del Dongo.', NULL, 3, 3),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380b30', 'Candide', 'Voltaire', 'Philosophie', 'Cultiver son jardin.', NULL, 8, 8);


-- D. INSERT LOANS (Varied Scenarios)

-- 1. Sara (Lecteur) has 1 borrowed book (Les Misérables) and 1 overdue (L'Étranger)
INSERT INTO public.loans (id, user_id, book_id, loan_date, due_date, status) VALUES
(uuid_generate_v4(), 'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'd0eebc99-9c0b-4ef8-bb6d-6bb9bd380b01', now() - interval '2 days', now() + interval '12 days', 'active'),
(uuid_generate_v4(), 'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'd0eebc99-9c0b-4ef8-bb6d-6bb9bd380b04', now() - interval '20 days', now() - interval '6 days', 'overdue');

-- 2. Thomas (Admin) has nothing borrowed currently.

-- 3. Mock Data for "Other" Users (Simulated by using Admin ID for now, or just logic)
-- Actually, to deplete "1984" stock to 0, we need to create loans.
-- We'll assign these loans to the 'Admin' user just to physically occupy the stock in database logic, 
-- even if it doesn't make perfect semantic sense, it tests the "Stock reduced" logic.
INSERT INTO public.loans (id, user_id, book_id, loan_date, due_date, status) VALUES
(uuid_generate_v4(), 'b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'd0eebc99-9c0b-4ef8-bb6d-6bb9bd380b03', now(), now() + interval '14 days', 'active'),
(uuid_generate_v4(), 'b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'd0eebc99-9c0b-4ef8-bb6d-6bb9bd380b03', now(), now() + interval '14 days', 'active'),
(uuid_generate_v4(), 'b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'd0eebc99-9c0b-4ef8-bb6d-6bb9bd380b03', now(), now() + interval '14 days', 'active');
-- (Assuming 1984 had 6 copies, we borrowed 3 more here, and set available_quantity=0 manually above for dramatic effect)
