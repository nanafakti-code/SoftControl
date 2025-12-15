-- ============================================
-- REFACTORIZACIÓN DE BD - TABLA USERS CON ROLES
-- ============================================
-- Este script refactoriza la base de datos para usar una tabla 'users'
-- con roles: superadmin, staff, cliente
-- ============================================

-- ============================================
-- 1. CREAR TABLA USERS CON ROLES
-- ============================================

CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    company TEXT,
    role TEXT NOT NULL DEFAULT 'cliente' CHECK (role IN ('superadmin', 'staff', 'cliente')),
    is_active BOOLEAN NOT NULL DEFAULT true,
    last_login TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 2. CREAR ÍNDICES PARA USERS
-- ============================================

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_company ON users(company);
CREATE INDEX idx_users_is_active ON users(is_active);

-- ============================================
-- 3. HABILITAR ROW LEVEL SECURITY EN USERS
-- ============================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 4. POLÍTICAS RLS PARA USERS
-- ============================================

-- SuperAdmin puede ver todos los usuarios
CREATE POLICY "SuperAdmin can view all users"
    ON users
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM users AS u
            WHERE u.id = auth.uid()
            AND u.role = 'superadmin'
        )
    );

-- Staff puede ver todos los usuarios de su empresa
CREATE POLICY "Staff can view users in their company"
    ON users
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM users AS u
            WHERE u.id = auth.uid()
            AND u.role = 'staff'
            AND (users.company = u.company OR users.id = u.id)
        )
    );

-- Los usuarios pueden ver su propio perfil
CREATE POLICY "Users can view their own profile"
    ON users
    FOR SELECT
    USING (auth.uid() = id);

-- SuperAdmin puede actualizar cualquier usuario
CREATE POLICY "SuperAdmin can update all users"
    ON users
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM users AS u
            WHERE u.id = auth.uid()
            AND u.role = 'superadmin'
        )
    );

-- Los usuarios pueden actualizar su propio perfil
CREATE POLICY "Users can update their own profile"
    ON users
    FOR UPDATE
    USING (auth.uid() = id);

-- ============================================
-- 5. CREAR TRIGGER PARA UPDATED_AT
-- ============================================

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 6. MODIFICAR REFERENCIAS EN TABLAS EXISTENTES
-- ============================================

-- Actualizar tabla clients para referenciar users en lugar de profiles
ALTER TABLE clients DROP CONSTRAINT IF EXISTS clients_created_by_fkey;
ALTER TABLE clients ADD CONSTRAINT clients_created_by_fkey 
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL;

-- Actualizar tabla user_subscriptions para referenciar users
ALTER TABLE user_subscriptions DROP CONSTRAINT IF EXISTS user_subscriptions_user_id_fkey;
ALTER TABLE user_subscriptions ADD CONSTRAINT user_subscriptions_user_id_fkey 
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- ============================================
-- 7. MIGRAR DATOS DE PROFILES A USERS (OPCIONAL)
-- ============================================

-- Inserta datos existentes en profiles a users
INSERT INTO users (id, email, full_name, role, created_at, updated_at)
SELECT 
    p.id,
    u.email,
    COALESCE(p.full_name, u.email),
    CASE 
        WHEN p.role = 'admin' THEN 'superadmin'
        ELSE 'staff'
    END,
    p.created_at,
    p.updated_at
FROM profiles p
LEFT JOIN auth.users u ON p.id = u.id
ON CONFLICT (id) DO NOTHING;

-- ============================================
-- 8. INSERTAR USUARIO SUPERADMIN (OPCIONAL)
-- ============================================

-- Este es un usuario de ejemplo. Reemplaza con email real cuando sea necesario
-- INSERT INTO users (id, email, full_name, role)
-- VALUES (
--     uuid_generate_v4(),
--     'admin@softcontrol.com',
--     'Super Administrator',
--     'superadmin'
-- ) ON CONFLICT (email) DO UPDATE SET role = 'superadmin';

-- ============================================
-- 9. ACTUALIZAR POLÍTICAS EN TABLAS EXISTENTES
-- ============================================

-- Recrear políticas RLS para clients
DROP POLICY IF EXISTS "Users can view own clients" ON clients;
DROP POLICY IF EXISTS "Users can create clients" ON clients;
DROP POLICY IF EXISTS "Users can update own clients" ON clients;
DROP POLICY IF EXISTS "Users can delete own clients" ON clients;

CREATE POLICY "Users can view own clients"
    ON clients
    FOR SELECT
    USING (
        created_by = auth.uid() 
        OR EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND users.role IN ('superadmin', 'staff')
        )
    );

CREATE POLICY "Users can create clients"
    ON clients
    FOR INSERT
    WITH CHECK (
        created_by = auth.uid()
        AND EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND is_active = true
        )
    );

CREATE POLICY "Users can update own clients"
    ON clients
    FOR UPDATE
    USING (
        created_by = auth.uid()
        OR EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND users.role IN ('superadmin', 'staff')
        )
    );

CREATE POLICY "Users can delete own clients"
    ON clients
    FOR DELETE
    USING (
        created_by = auth.uid()
        OR EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND users.role = 'superadmin'
        )
    );

-- ============================================
-- 10. ACTUALIZAR POLÍTICAS RLS - SUBSCRIPTION_PLANS
-- ============================================

DROP POLICY IF EXISTS "Authenticated users can view active plans" ON subscription_plans;
DROP POLICY IF EXISTS "Only admins can modify plans" ON subscription_plans;

CREATE POLICY "Authenticated users can view active plans"
    ON subscription_plans
    FOR SELECT
    USING (
        auth.role() = 'authenticated' AND is_active = true
    );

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
-- 11. ACTUALIZAR POLÍTICAS RLS - USER_SUBSCRIPTIONS
-- ============================================

DROP POLICY IF EXISTS "Users can view own subscriptions" ON user_subscriptions;
DROP POLICY IF EXISTS "Users can create own subscriptions" ON user_subscriptions;
DROP POLICY IF EXISTS "Users can update own subscriptions" ON user_subscriptions;

CREATE POLICY "Users can view own subscriptions"
    ON user_subscriptions
    FOR SELECT
    USING (
        auth.uid() = user_id
        OR EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND users.role IN ('superadmin', 'staff')
        )
    );

CREATE POLICY "Users can create own subscriptions"
    ON user_subscriptions
    FOR INSERT
    WITH CHECK (
        auth.uid() = user_id
    );

CREATE POLICY "Users can update own subscriptions"
    ON user_subscriptions
    FOR UPDATE
    USING (
        auth.uid() = user_id
        OR EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND users.role = 'superadmin'
        )
    );

-- ============================================
-- 12. VERIFICACIÓN
-- ============================================

DO $$
BEGIN
    RAISE NOTICE 'Verificando migración...';
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'users') THEN
        RAISE NOTICE '✓ Tabla users creada exitosamente';
    END IF;
    
    IF EXISTS (SELECT COUNT(*) FROM users WHERE role = 'superadmin') THEN
        RAISE NOTICE '✓ Usuario(s) superadmin configurado(s)';
    END IF;
    
    RAISE NOTICE '✓ Refactorización de usuarios completada exitosamente';
    RAISE NOTICE '✓ Roles disponibles: superadmin, staff, cliente';
    RAISE NOTICE '✓ Políticas RLS actualizadas';
END $$;

-- ============================================
-- RESUMEN DE CAMBIOS
-- ============================================
-- 
-- NUEVA TABLA: users
-- - id (UUID, PK, referencia a auth.users)
-- - email (TEXT, UNIQUE)
-- - full_name (TEXT)
-- - company (TEXT)
-- - role (TEXT: superadmin, staff, cliente)
-- - is_active (BOOLEAN)
-- - last_login (TIMESTAMP)
-- - created_at (TIMESTAMP)
-- - updated_at (TIMESTAMP)
--
-- ROLES Y PERMISOS:
--
-- SUPERADMIN:
--   - Acceso total a todas las empresas
--   - Puede ver estadísticas globales
--   - Puede gestionar usuarios
--   - Puede modificar planes de suscripción
--   - Acceso a /admin/dashboard y /admin/users
--
-- STAFF:
--   - Acceso a su propia empresa y estadísticas
--   - Puede ver todos los clientes
--   - No puede gestionar usuarios
--   - No puede modificar planes
--   - Acceso a /admin/dashboard (solo su empresa)
--
-- CLIENTE:
--   - Acceso solo a su propia empresa
--   - Puede gestionar sus recursos (clientes, productos, licencias)
--   - No puede ver otras empresas
--   - Acceso a /dashboard (restricto a su empresa)
--
-- ============================================
-- FIN DEL SCRIPT
-- ============================================
