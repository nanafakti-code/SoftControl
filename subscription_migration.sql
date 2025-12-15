-- ============================================
-- SISTEMA DE SUSCRIPCIONES - MIGRACIÓN SQL
-- ============================================
-- Este script crea las tablas necesarias para el sistema
-- de suscripciones de SoftControl
-- ============================================

-- ============================================
-- 1. ELIMINAR TABLAS EXISTENTES (SI EXISTEN)
-- ============================================

DROP TABLE IF EXISTS user_subscriptions CASCADE;
DROP TABLE IF EXISTS subscription_plans CASCADE;

-- ============================================
-- 2. CREAR TABLA DE PLANES
-- ============================================

CREATE TABLE subscription_plans (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    display_name TEXT NOT NULL,
    description TEXT,
    price_monthly DECIMAL(10, 2) NOT NULL,
    features JSONB NOT NULL DEFAULT '[]'::jsonb,
    max_clients INTEGER NOT NULL DEFAULT 10,
    max_products INTEGER NOT NULL DEFAULT 5,
    max_licenses INTEGER NOT NULL DEFAULT 10,
    is_active BOOLEAN NOT NULL DEFAULT true,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 3. CREAR TABLA DE SUSCRIPCIONES DE USUARIOS
-- ============================================

CREATE TABLE user_subscriptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    plan_id UUID NOT NULL REFERENCES subscription_plans(id) ON DELETE RESTRICT,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'cancelled', 'expired', 'trial')),
    started_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, plan_id)
);

-- ============================================
-- 4. CREAR ÍNDICES
-- ============================================

CREATE INDEX idx_user_subscriptions_user_id ON user_subscriptions(user_id);
CREATE INDEX idx_user_subscriptions_plan_id ON user_subscriptions(plan_id);
CREATE INDEX idx_user_subscriptions_status ON user_subscriptions(status);
CREATE INDEX idx_subscription_plans_is_active ON subscription_plans(is_active);

-- ============================================
-- 5. HABILITAR ROW LEVEL SECURITY
-- ============================================

ALTER TABLE subscription_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_subscriptions ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 6. POLÍTICAS RLS - SUBSCRIPTION_PLANS
-- ============================================

-- Todos los usuarios autenticados pueden ver los planes activos
CREATE POLICY "Authenticated users can view active plans"
    ON subscription_plans
    FOR SELECT
    USING (auth.role() = 'authenticated' AND is_active = true);

-- Solo superadmin pueden modificar planes
CREATE POLICY "Only superadmin can modify plans"
    ON subscription_plans
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND users.role = 'superadmin'
        )
    );

-- ============================================
-- 7. POLÍTICAS RLS - USER_SUBSCRIPTIONS
-- ============================================

-- Los usuarios pueden ver sus propias suscripciones
CREATE POLICY "Users can view own subscriptions"
    ON user_subscriptions
    FOR SELECT
    USING (auth.uid() = user_id);

-- Los usuarios pueden crear sus propias suscripciones
CREATE POLICY "Users can create own subscriptions"
    ON user_subscriptions
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Los usuarios pueden actualizar sus propias suscripciones
CREATE POLICY "Users can update own subscriptions"
    ON user_subscriptions
    FOR UPDATE
    USING (auth.uid() = user_id);

-- ============================================
-- 8. TRIGGERS PARA UPDATED_AT
-- ============================================

CREATE TRIGGER update_subscription_plans_updated_at
    BEFORE UPDATE ON subscription_plans
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_subscriptions_updated_at
    BEFORE UPDATE ON user_subscriptions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 9. INSERTAR PLANES PREDEFINIDOS
-- ============================================

INSERT INTO subscription_plans (name, display_name, description, price_monthly, features, max_clients, max_products, max_licenses, sort_order) VALUES
(
    'gratuito',
    'Plan Gratuito',
    'Para empezar sin coste',
    0.00,
    '["Hasta 5 clientes", "Hasta 2 productos", "Hasta 5 licencias", "Soporte por email", "Acceso al dashboard"]'::jsonb,
    5,
    2,
    5,
    0
),
(
    'basico',
    'Plan Básico',
    'Perfecto para empezar',
    9.99,
    '["Hasta 10 clientes", "Hasta 5 productos", "Hasta 10 licencias", "Soporte por email", "Acceso al dashboard"]'::jsonb,
    10,
    5,
    10,
    1
),
(
    'profesional',
    'Plan Profesional',
    'Para negocios en crecimiento',
    29.99,
    '["Hasta 50 clientes", "Hasta 25 productos", "Hasta 50 licencias", "Soporte prioritario", "Reportes avanzados", "Exportación de datos", "API access"]'::jsonb,
    50,
    25,
    50,
    2
),
(
    'enterprise',
    'Plan Enterprise',
    'Solución completa para empresas',
    99.99,
    '["Clientes ilimitados", "Productos ilimitados", "Licencias ilimitadas", "Soporte 24/7", "Gestor de cuenta dedicado", "Personalización completa", "SLA garantizado", "Integraciones personalizadas"]'::jsonb,
    999999,
    999999,
    999999,
    3
);

-- ============================================
-- 10. VERIFICACIÓN
-- ============================================

DO $$
BEGIN
    RAISE NOTICE 'Verificando tablas creadas...';
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'subscription_plans') THEN
        RAISE NOTICE '✓ Tabla subscription_plans creada';
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'user_subscriptions') THEN
        RAISE NOTICE '✓ Tabla user_subscriptions creada';
    END IF;
    
    RAISE NOTICE '✓ Migración de suscripciones completada exitosamente';
    RAISE NOTICE '✓ Se insertaron 4 planes: Gratuito, Básico, Profesional, Enterprise';
END $$;

-- ============================================
-- FIN DEL SCRIPT
-- ============================================

-- INSTRUCCIONES:
-- 1. Abre el SQL Editor en Supabase
-- 2. Copia y pega este script completo
-- 3. Ejecuta el script
-- 4. Verifica que las tablas se crearon correctamente
-- 5. Los usuarios podrán suscribirse a los planes desde la web
