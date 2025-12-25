-- =====================================================================
-- LIBRA TECH - FONCTIONS MAÎTRESSES (RPC) : EMPRUNTS ET RÉSERVATIONS
-- =====================================================================

-- 1. FONCTION : EMPRUNTER UN LIVRE (borrow_book)
-- Gère la transaction, la vérification de quantité et la création du prêt.
CREATE OR REPLACE FUNCTION public.borrow_book(p_book_id uuid)
RETURNS void AS $$
DECLARE
    v_available_qty integer;
BEGIN
    -- 1. Vérifier la quantité disponible
    SELECT available_quantity INTO v_available_qty
    FROM public.books
    WHERE id = p_book_id
    FOR UPDATE; -- Verrouiller la ligne pour éviter les conflits concurrents

    IF v_available_qty <= 0 THEN
        RAISE EXCEPTION 'Ce livre n''est plus disponible en rayon.';
    END IF;

    -- 2. Créer l'entrée dans la table des prêts
    INSERT INTO public.loans (user_id, book_id, loan_date, due_date, status)
    VALUES (
        auth.uid(), 
        p_book_id, 
        now(), 
        now() + interval '14 days', 
        'active'::loan_status
    );

    -- 3. Décrémenter la quantité
    UPDATE public.books
    SET 
        available_quantity = available_quantity - 1,
        status = CASE WHEN (available_quantity - 1) = 0 THEN 'borrowed'::book_status ELSE status END,
        updated_at = now()
    WHERE id = p_book_id;

END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. FONCTION : RÉSERVER UN LIVRE (reserve_book)
CREATE OR REPLACE FUNCTION public.reserve_book(p_book_id uuid)
RETURNS void AS $$
BEGIN
    INSERT INTO public.reservations (user_id, book_id, reservation_date, status)
    VALUES (
        auth.uid(), 
        p_book_id, 
        now(), 
        'pending'::reservation_status
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. DROITS D'EXÉCUTION
GRANT EXECUTE ON FUNCTION public.borrow_book(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reserve_book(uuid) TO authenticated;

-- Forcer la recharge du schéma pour PostgREST
NOTIFY pgrst, 'reload schema';
