-- =====================================================================
-- LIBRA TECH - SCÉNARIOS DE TEST (GRAND SEED)
-- =====================================================================

-- 1. CRÉATION D'UTILISATEURS (LECTEURS)
-- On utilise des UUID fixes pour pouvoir lier les emprunts facilement dans ce script.
-- Note: Ces utilisateurs doivent exister dans auth.users pour être 100% fonctionnels, 
-- mais pour le test de l'interface, les profils suffisent.

INSERT INTO public.profiles (id, email, full_name, role)
VALUES 
  ('a1111111-1111-1111-1111-111111111111', 'lecteur.actif@test.com', 'Jean Actif', 'reader'),
  ('b2222222-2222-2222-2222-222222222222', 'lecteur.retard@test.com', 'Alice Retard', 'reader'),
  ('c3333333-3333-3333-3333-333333333333', 'lecteur.fidele@test.com', 'Marc Fidele', 'reader')
ON CONFLICT (id) DO NOTHING;

-- 2. AJOUT DE LIVRES SPÉCIFIQUES POUR LES TESTS
INSERT INTO public.books (id, title, author, category, quantity, available_quantity, status)
VALUES 
  ('f1111111-f111-f111-f111-f11111111111', 'Livre en Retard', 'Auteur Stressé', 'Test', 1, 0, 'borrowed'),
  ('f2222222-f222-f222-f222-f22222222222', 'Livre Disponible', 'Auteur Zen', 'Test', 5, 5, 'available'),
  ('f3333333-f333-f333-f333-f33333333333', 'Livre en Réparation', 'Auteur Malchanceux', 'Test', 1, 0, 'maintenance'),
  ('f4444444-f444-f444-f444-f44444444444', 'Livre Populaire', 'Star Ecrivain', 'Best-Seller', 10, 2, 'available')
ON CONFLICT (id) DO NOTHING;

-- 3. CRÉATION DES EMPRUNTS (DIVERSE SCÉNARIOS)

-- Scénario 1: Emprunt en retard (Date d'échéance passée)
INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
VALUES (
  'b2222222-2222-2222-2222-222222222222', 
  'f1111111-f111-f111-f111-f11111111111', 
  now() - interval '20 days', 
  now() - interval '6 days', 
  'active'
) ON CONFLICT DO NOTHING;

-- Scénario 2: Emprunt actif (Ok)
INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
VALUES (
  'a1111111-1111-1111-1111-111111111111', 
  'f4444444-f444-f444-f444-f44444444444', 
  now() - interval '2 days', 
  now() + interval '12 days', 
  'active'
) ON CONFLICT DO NOTHING;

-- Scénario 3: Emprunt déjà rendu
INSERT INTO public.loans (user_id, book_id, loan_date, due_date, return_date, status)
VALUES (
  'c3333333-3333-3333-3333-333333333333', 
  'f2222222-f222-f222-f222-f22222222222', 
  now() - interval '30 days', 
  now() - interval '16 days', 
  now() - interval '18 days', 
  'returned'
) ON CONFLICT DO NOTHING;

-- Scénario 4: Emprunt renouvelé 2 fois
INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status, renewals_count)
VALUES (
  'c3333333-3333-3333-3333-333333333333', 
  'f4444444-f444-f444-f444-f44444444444', 
  now() - interval '40 days', 
  now() + interval '5 days', 
  'active',
  2
) ON CONFLICT DO NOTHING;

-- 4. MISE À JOUR AUTOMATIQUE DU STATUT 'OVERDUE'
-- Ce petit bloc permet de marquer les anciens emprunts comme étant en retard officiellement
UPDATE public.loans 
SET status = 'overdue' 
WHERE status = 'active' AND due_date < now();

-- 5. RELOAD API
NOTIFY pgrst, 'reload schema';
