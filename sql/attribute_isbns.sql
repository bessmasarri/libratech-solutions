-- =====================================================================
-- LIBRA TECH - ATTRIBUTE ISBNS TO ALL BOOKS
-- =====================================================================

DO $$
DECLARE
    book_rec RECORD;
    i INTEGER := 1;
    base_isbn TEXT := '978-0-12-';
    new_isbn TEXT;
BEGIN
    FOR book_rec IN SELECT id FROM public.books WHERE isbn IS NULL OR isbn = 'N/A' OR isbn = '' LOOP
        -- Generate a simple unique ISBN-like string
        -- For a real ISBN, the last digit is a checksum, but for this project, 
        -- we'll use a unique format that looks professional.
        new_isbn := base_isbn || LPAD(i::TEXT, 6, '0');
        
        UPDATE public.books 
        SET isbn = new_isbn
        WHERE id = book_rec.id;
        
        i := i + 1;
    END LOOP;
    
    RAISE NOTICE '% livres mis à jour avec un numéro ISBN.', i - 1;
END $$;
