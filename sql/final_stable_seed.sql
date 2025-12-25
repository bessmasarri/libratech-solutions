-- =====================================================================
-- LIBRA TECH - SYNCHRONISATION SCHÉMA ET SEED FINAL
-- =====================================================================

-- 1. FORCE LA MISE À JOUR DU SCHÉMA (Si pas encore fait)
-- On s'assure que toutes les colonnes existent avant d'insérer
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS loan_date TIMESTAMP WITH TIME ZONE DEFAULT NOW();
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS due_date TIMESTAMP WITH TIME ZONE;
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS status public.loan_status DEFAULT 'active'::public.loan_status;
ALTER TABLE public.loans ADD COLUMN IF NOT EXISTS renewals_count INTEGER DEFAULT 0;

-- 2. RÉPARATION DES PERMISSIONS (Crucial pour l'erreur "Schema query failed")
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;

-- 3. INSERTION LIVRES SANS DOUBLONS
INSERT INTO public.books (title, author, category, quantity, available_quantity, status)
VALUES 
  ('Livre en Retard', 'Auteur Stressé', 'Thriller', 1, 0, 'borrowed'::book_status),
  ('Livre Disponible', 'Auteur Zen', 'Philosophie', 5, 5, 'available'::book_status),
  ('Livre en Réparation', 'Auteur Malchanceux', 'Technique', 1, 0, 'maintenance'::book_status),
  ('Livre Populaire', 'Star Ecrivain', 'Best-Seller', 10, 2, 'available'::book_status)
ON CONFLICT DO NOTHING;

-- 4. INSERTION EMPRUNTS DE TEST SUR VOTRE COMPTE
DO $$
DECLARE
  current_admin_id uuid;
  retard_book_id uuid;
  ok_book_id uuid;
BEGIN
  -- Récupérer votre ID (Admin connecté)
  SELECT id INTO current_admin_id FROM public.profiles WHERE role = 'admin' LIMIT 1;
  
  -- Récupérer les IDs des livres créés plus haut
  SELECT id INTO retard_book_id FROM public.books WHERE title = 'Livre en Retard' LIMIT 1;
  SELECT id INTO ok_book_id FROM public.books WHERE title = 'Livre Disponible' LIMIT 1;

  IF current_admin_id IS NOT NULL THEN
    -- On vide les anciens emprunts de test pour éviter les doublons
    -- DELETE FROM public.loans WHERE user_id = current_admin_id;

    -- Emprunt 1 : Retard (Echéance il y a 5 jours)
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (current_admin_id, retard_book_id, (now() - interval '15 days'), (now() - interval '5 days'), 'overdue'::loan_status);

    -- Emprunt 2 : En cours
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (current_admin_id, ok_book_id, (now() - interval '1 day'), (now() + interval '13 days'), 'active'::loan_status);

    RAISE NOTICE 'Données de test injectées !';
  END IF;
END $$;

NOTIFY pgrst, 'reload schema';
