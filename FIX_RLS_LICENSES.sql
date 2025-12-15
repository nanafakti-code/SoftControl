/**
 * =============================================================================
 * ACTUALIZAR RLS PARA LICENSES
 * =============================================================================
 * 
 * Reglas:
 * - Usuarios normales: solo ven sus propias licencias (user_id = auth.uid())
 * - Superadmin y Staff: ven todas las licencias
 * 
 * =============================================================================
 */

-- Eliminar políticas antiguas
DROP POLICY IF EXISTS "Authenticated users can view licenses" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can create licenses" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can update licenses" ON licenses;
DROP POLICY IF EXISTS "Authenticated users can delete licenses" ON licenses;

-- POLÍTICA SELECT: Ver licencias
CREATE POLICY "Users can view own licenses, admins see all"
    ON licenses
    FOR SELECT
    USING (
        auth.role() = 'authenticated' AND (
            -- Usuario ve sus propias licencias
            user_id = auth.uid()
            OR
            -- Superadmin y Staff ven todas
            (
                SELECT role FROM profiles 
                WHERE id = auth.uid()
            ) IN ('superadmin', 'staff')
        )
    );

-- POLÍTICA INSERT: Crear licencias
CREATE POLICY "Authenticated users can create licenses"
    ON licenses
    FOR INSERT
    WITH CHECK (
        auth.role() = 'authenticated' AND
        user_id = auth.uid()
    );

-- POLÍTICA UPDATE: Actualizar licencias
CREATE POLICY "Users can update own licenses, admins can update all"
    ON licenses
    FOR UPDATE
    USING (
        auth.role() = 'authenticated' AND (
            user_id = auth.uid()
            OR
            (
                SELECT role FROM profiles 
                WHERE id = auth.uid()
            ) IN ('superadmin', 'staff')
        )
    );

-- POLÍTICA DELETE: Eliminar licencias
CREATE POLICY "Users can delete own licenses, admins can delete all"
    ON licenses
    FOR DELETE
    USING (
        auth.role() = 'authenticated' AND (
            user_id = auth.uid()
            OR
            (
                SELECT role FROM profiles 
                WHERE id = auth.uid()
            ) IN ('superadmin', 'staff')
        )
    );

-- Verificar que RLS está habilitado
ALTER TABLE licenses ENABLE ROW LEVEL SECURITY;

-- Mostrar las políticas creadas
SELECT * FROM pg_policies WHERE tablename = 'licenses';
