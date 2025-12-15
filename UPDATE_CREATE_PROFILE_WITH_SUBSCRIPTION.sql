-- =============================================================================
-- UPDATE: FUNCIÓN create_profile PARA ASIGNAR SUBSCRIPCIÓN GRATUITA
-- =============================================================================
--
-- Cambio: Al crear un usuario, automáticamente se le asigna el plan gratuito
-- en la tabla user_subscriptions

DROP FUNCTION IF EXISTS create_profile(UUID, VARCHAR, VARCHAR, VARCHAR) CASCADE;

CREATE OR REPLACE FUNCTION create_profile(
    p_id UUID,
    p_email VARCHAR,
    p_full_name VARCHAR,
    p_role VARCHAR
)
RETURNS TABLE(success BOOLEAN, message TEXT) AS $$
DECLARE
    v_free_plan_id UUID;
BEGIN
    -- Obtener el ID del plan gratuito
    SELECT id INTO v_free_plan_id FROM subscription_plans 
    WHERE name = 'Free' LIMIT 1;
    
    -- Si no existe el plan gratuito, crear error
    IF v_free_plan_id IS NULL THEN
        RETURN QUERY SELECT false::BOOLEAN, 'Plan gratuito no encontrado'::TEXT;
        RETURN;
    END IF;
    
    -- Insertar el perfil
    INSERT INTO profiles (id, email, full_name, role, is_active)
    VALUES (p_id, p_email, p_full_name, p_role, true);
    
    -- Asignar automáticamente el plan gratuito
    INSERT INTO user_subscriptions (user_id, plan_id, status, started_at)
    VALUES (p_id, v_free_plan_id, 'active', NOW());
    
    RETURN QUERY SELECT true::BOOLEAN, 'Perfil creado exitosamente con plan gratuito'::TEXT;
EXCEPTION WHEN OTHERS THEN
    RETURN QUERY SELECT false::BOOLEAN, SQLERRM::TEXT;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Verificación
SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_name = 'create_profile'
AND routine_schema = 'public';
