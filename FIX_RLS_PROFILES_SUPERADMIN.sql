-- =============================================================================
-- FIX: AGREGAR POLÍTICA RLS PARA SUPERADMIN EN TABLA PROFILES
-- =============================================================================
-- 
-- Problema: El superadmin no puede ver otros perfiles porque la RLS
-- solo permite que cada usuario vea su propio perfil.
-- 
-- Solución: Agregar policies que permitan al superadmin ver todos los perfiles

-- Primero, ELIMINAR las políticas existentes
DROP POLICY IF EXISTS "Users can view their own profile" ON profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON profiles;

-- Crear nuevas policies más flexibles:

-- 1. El superadmin puede ver todos los perfiles
CREATE POLICY "Superadmin can view all profiles" ON profiles
AS PERMISSIVE FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM profiles p
        WHERE p.id = auth.uid()
        AND p.role = 'superadmin'
    )
);

-- 2. Los usuarios pueden ver su propio perfil
CREATE POLICY "Users can view their own profile" ON profiles
AS PERMISSIVE FOR SELECT TO authenticated
USING (id = auth.uid());

-- 3. Mantener la política de actualización del propio perfil
CREATE POLICY "Users can update their own profile" ON profiles
AS PERMISSIVE FOR UPDATE TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

-- 4. El superadmin puede actualizar cualquier perfil
CREATE POLICY "Superadmin can update all profiles" ON profiles
AS PERMISSIVE FOR UPDATE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM profiles p
        WHERE p.id = auth.uid()
        AND p.role = 'superadmin'
    )
);

-- =============================================================================
-- VERIFICACIÓN FINAL
-- =============================================================================
SELECT policyname, cmd, permissive
FROM pg_policies
WHERE tablename = 'profiles'
ORDER BY policyname;
