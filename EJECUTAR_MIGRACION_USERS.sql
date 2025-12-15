-- ============================================
-- GUÍA DE EJECUCIÓN - MIGRACIÓN A TABLA USERS
-- ============================================
-- Instrucciones paso a paso para migrar a la nueva tabla users

-- ============================================
-- PASO 1: CREAR TABLA USERS
-- ============================================
-- Copia y pega en Supabase SQL Editor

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

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_company ON users(company);
CREATE INDEX idx_users_is_active ON users(is_active);

ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- ============================================
-- PASO 2: MIGRAR DATOS DE PROFILES A USERS
-- ============================================

INSERT INTO users (id, email, full_name, role, created_at, updated_at)
SELECT 
    p.id,
    u.email,
    COALESCE(p.full_name, u.email),
    CASE 
        WHEN p.role = 'admin' THEN 'superadmin'
        WHEN p.role = 'staff' THEN 'staff'
        ELSE 'cliente'
    END,
    p.created_at,
    p.updated_at
FROM profiles p
LEFT JOIN auth.users u ON p.id = u.id
ON CONFLICT (id) DO NOTHING;

-- ============================================
-- PASO 3: ACTUALIZAR REFERENCIAS EN OTRAS TABLAS
-- ============================================

-- Actualizar foreign key en clients
ALTER TABLE clients DROP CONSTRAINT IF EXISTS clients_created_by_fkey;
ALTER TABLE clients ADD CONSTRAINT clients_created_by_fkey 
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL;

-- Actualizar foreign key en user_subscriptions
ALTER TABLE user_subscriptions DROP CONSTRAINT IF EXISTS user_subscriptions_user_id_fkey;
ALTER TABLE user_subscriptions ADD CONSTRAINT user_subscriptions_user_id_fkey 
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- ============================================
-- PASO 4: CREAR POLÍTICAS RLS PARA USERS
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

-- Staff puede ver usuarios de su empresa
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
-- PASO 5: CREAR TRIGGER PARA UPDATED_AT
-- ============================================

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- PASO 6: ACTUALIZAR POLÍTICAS RLS EXISTENTES
-- ============================================

-- Actualizar políticas en subscription_plans
DROP POLICY IF EXISTS "Only admins can modify plans" ON subscription_plans;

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

-- Actualizar políticas en user_subscriptions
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
    WITH CHECK (auth.uid() = user_id);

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

-- Actualizar políticas en clients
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
-- PASO 7: ASIGNAR SUPERADMIN
-- ============================================

-- Asigna SuperAdmin a admin@softcontrol.com (ejecutar UNA SOLA VEZ)
UPDATE users 
SET role = 'superadmin' 
WHERE email = 'admin@softcontrol.com';

-- Verifica que se asignó correctamente
SELECT id, email, full_name, role FROM users WHERE role = 'superadmin';

-- ============================================
-- PASO 8: VERIFICACIÓN FINAL
-- ============================================

-- Ver todos los usuarios
SELECT id, email, full_name, company, role, is_active, created_at
FROM users
ORDER BY created_at DESC;

-- Ver cantidad por rol
SELECT role, COUNT(*) as cantidad
FROM users
GROUP BY role
ORDER BY role;

-- Ver si hay usuarios sin rol (deben tener 'cliente' por defecto)
SELECT * FROM users WHERE role IS NULL;

-- Verificar referencias en clients
SELECT COUNT(*) as clientes_sin_creador
FROM clients
WHERE created_by IS NULL;

-- Verificar referencias en user_subscriptions
SELECT COUNT(*) as suscripciones_sin_usuario
FROM user_subscriptions
WHERE user_id IS NULL;

-- ============================================
-- PASO 9: LIMPIAR (OPCIONAL)
-- ============================================

-- SOLO SI TODO FUNCIONA CORRECTAMENTE:
-- Puedes dropear la tabla profiles cuando ya no la necesites
-- DROP TABLE IF EXISTS profiles CASCADE;

-- ============================================
-- FIN DE MIGRACIÓN
-- ============================================

-- ✅ Si no hay errores, la migración fue exitosa
-- ✅ Los usuarios deberían poder entrar y ver sus dashboards según su rol
-- ✅ SuperAdmin tendrá acceso a /admin/dashboard y /admin/users
-- ✅ Staff tendrá acceso a /admin/dashboard (solo su empresa)
-- ✅ Cliente verá su dashboard normal
