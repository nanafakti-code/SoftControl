    -- =============================================================================
    -- FIX: MODIFICAR FUNCIÓN create_profile PARA NO CREAR AUTOMÁTICAMENTE EN clients
    -- =============================================================================
    --
    -- Cambio: La función now() solo crea en profiles, no en clients automáticamente

    DROP FUNCTION IF EXISTS create_profile(UUID, VARCHAR, VARCHAR, VARCHAR) CASCADE;

    CREATE OR REPLACE FUNCTION create_profile(
        p_id UUID,
        p_email VARCHAR,
        p_full_name VARCHAR,
        p_role VARCHAR
    )
    RETURNS TABLE(success BOOLEAN, message TEXT) AS $$
    BEGIN
        -- Solo insertar en profiles, sin crear automáticamente en clients
        INSERT INTO profiles (id, email, full_name, role, is_active)
        VALUES (p_id, p_email, p_full_name, p_role, true);
        
        RETURN QUERY SELECT true::BOOLEAN, 'Perfil creado exitosamente'::TEXT;
    EXCEPTION WHEN OTHERS THEN
        RETURN QUERY SELECT false::BOOLEAN, SQLERRM::TEXT;
    END;
    $$ LANGUAGE plpgsql SECURITY DEFINER;

    -- Verificación
    SELECT routine_name, routine_type
    FROM information_schema.routines
    WHERE routine_name = 'create_profile'
    AND routine_schema = 'public';
