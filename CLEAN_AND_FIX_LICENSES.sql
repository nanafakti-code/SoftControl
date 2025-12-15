/**
 * =============================================================================
 * LIMPIAR Y REPARAR LICENCIAS DESDE CERO
 * =============================================================================
 */

-- 1. ELIMINAR TODAS LAS LICENCIAS EXISTENTES
DELETE FROM licenses;

-- 2. ELIMINAR LAS POLÍTICAS EXISTENTES
DROP POLICY IF EXISTS "Users can view own licenses, admins see all" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can create licenses" ON licenses;
DROP POLICY IF EXISTS "Users can update own licenses, admins can update all" ON licenses;
DROP POLICY IF EXISTS "Users can delete own licenses, admins can delete all" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can view licenses" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can create licenses" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can update licenses" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can delete licenses" ON licenses;

-- 3. DESHABILITAR RLS TEMPORALMENTE PARA VERIFICAR LA TABLA
ALTER TABLE licenses DISABLE ROW LEVEL SECURITY;

-- 4. VERIFICAR LA ESTRUCTURA DE LA TABLA
-- Ejecuta esto para ver qué columnas tiene:
-- SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'licenses';

-- 5. RECREAR LAS POLÍTICAS RLS CORRECTAMENTE
ALTER TABLE licenses ENABLE ROW LEVEL SECURITY;

-- POLÍTICA SELECT: Ver licencias
CREATE POLICY "licenses_select_policy"
    ON licenses
    FOR SELECT
    USING (
        -- El usuario ve sus propias licencias
        user_id = auth.uid()
        OR
        -- O es un administrador/staff
        auth.jwt() ->> 'role' IN ('superadmin', 'staff')
    );

-- POLÍTICA INSERT: Crear licencias (solo propias)
CREATE POLICY "licenses_insert_policy"
    ON licenses
    FOR INSERT
    WITH CHECK (
        user_id = auth.uid()
    );

-- POLÍTICA UPDATE: Actualizar licencias
CREATE POLICY "licenses_update_policy"
    ON licenses
    FOR UPDATE
    USING (
        user_id = auth.uid()
        OR
        auth.jwt() ->> 'role' IN ('superadmin', 'staff')
    )
    WITH CHECK (
        user_id = auth.uid()
        OR
        auth.jwt() ->> 'role' IN ('superadmin', 'staff')
    );

-- POLÍTICA DELETE: Eliminar licencias
CREATE POLICY "licenses_delete_policy"
    ON licenses
    FOR DELETE
    USING (
        user_id = auth.uid()
        OR
        auth.jwt() ->> 'role' IN ('superadmin', 'staff')
    );

-- 6. VERIFICAR QUE LAS POLÍTICAS SE CREARON
SELECT schemaname, tablename, policyname, qual, with_check FROM pg_policies WHERE tablename = 'licenses' ORDER BY policyname;
