-- =============================================================================
-- FUNCIÓN: update_user_subscription - Para cambiar el plan de suscripción
-- =============================================================================
--
-- Permite actualizar la suscripción de un usuario a un plan diferente
-- La suscripción anterior se marca como 'cancelled' y se activa la nueva

CREATE OR REPLACE FUNCTION update_user_subscription(
    p_user_id UUID,
    p_new_plan_id UUID
)
RETURNS TABLE(success BOOLEAN, message TEXT) AS $$
BEGIN
    -- Cancelar la suscripción anterior
    UPDATE user_subscriptions 
    SET status = 'cancelled'
    WHERE user_id = p_user_id AND status = 'active';
    
    -- Crear la nueva suscripción
    INSERT INTO user_subscriptions (user_id, plan_id, status, started_at)
    VALUES (p_user_id, p_new_plan_id, 'active', NOW());
    
    RETURN QUERY SELECT true::BOOLEAN, 'Suscripción actualizada exitosamente'::TEXT;
EXCEPTION WHEN OTHERS THEN
    RETURN QUERY SELECT false::BOOLEAN, SQLERRM::TEXT;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Verificación
SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_name = 'update_user_subscription'
AND routine_schema = 'public';
