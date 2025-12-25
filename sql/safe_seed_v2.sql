-- =====================================================================
-- LIBRA TECH - SCÉNARIOS DE TEST SÉCURISÉS (V2)
-- =====================================================================

-- 1. RÉPARATION DES DERNIÈRES PERMISSIONS (Pour corriger "Schema query failed")
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
NOTIFY pgrst, 'reload schema';

-- 2. AJOUT DE LIVRES SPÉCIFIQUES POUR LES TESTS (SANS DOUBLONS)
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
VALUES 
  ('Livre en Retard', 'Auteur Stressé', 'Test', 1, 0, 'borrowed'::book_status),
  ('Livre Disponible', 'Auteur Zen', 'Test', 5, 5, 'available'::book_status),
  ('Livre en Réparation', 'Auteur Malchanceux', 'Test', 1, 0, 'maintenance'::book_status),
  ('Livre Populaire', 'Star Ecrivain', 'Best-Seller', 10, 2, 'available'::book_status)
ON CONFLICT DO NOTHING;

-- 3. GESTION DES UTILISATEURS POUR LE SEED
-- Note: On ne peut pas insérer d'UUID fantaisistes dans profiles car il y a une Clé Étrangère vers auth.users.
-- On va donc utiliser l'ID de l'admin actuel pour créer des exemples d'emprunts réels.

DO $$
DECLARE
  current_admin_id uuid;
  retard_book_id uuid;
  ok_book_id uuid;
BEGIN
  -- Récupérer l'admin actuel (celui qui execute le script)
  SELECT id INTO current_admin_id FROM public.profiles WHERE role = 'admin' LIMIT 1;
  
  -- Récupérer les IDs des nouveaux livres
  SELECT id INTO retard_book_id FROM public.books WHERE title = 'Livre en Retard' LIMIT 1;
  SELECT id INTO ok_book_id FROM public.books WHERE title = 'Livre Disponible' LIMIT 1;

  IF current_admin_id IS NOT NULL THEN
    -- Scénario 1: Un emprunt en retard pour l'admin actuel
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (current_admin_id, retard_book_id, now() - interval '20 days', now() - interval '5 days', 'active')
    ON CONFLICT DO NOTHING;

    -- Scénario 2: Un emprunt normal
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (current_admin_id, ok_book_id, now() - interval '2 days', now() + interval '12 days', 'active')
    ON CONFLICT DO NOTHING;

    RAISE NOTICE 'Scénarios de test injectés pour l''utilisateur admin actuel.';
  ELSE
    RAISE NOTICE 'Aucun admin trouvé. Créez d''abord votre compte via le site ou le script create_new_admin.';
  END IF;
END $$;
