-- =============================================================================
-- FIX: AGREGAR POLÍTICA RLS MÁS PERMISIVA PARA SUPERADMIN EN PROFILES
-- =============================================================================
-- 
-- Problema: El superadmin no puede obtener su propio perfil porque
-- las RLS están bloqueando la consulta
--
-- Solución: Crear una política de lectura sin condiciones complejas para superadmin

-- Primero, eliminar las políticas problemáticas
DROP POLICY IF EXISTS "Superadmin can view all profiles" ON profiles;

-- Crear una política más simple y directa
CREATE POLICY "Superadmin view all profiles" ON profiles
AS PERMISSIVE FOR SELECT TO authenticated
USING (
    auth.uid() IN (
        SELECT id FROM profiles 
        WHERE role = 'superadmin'
    )
);

-- También asegurarse de que el usuario pueda ver su propio perfil siempre
DROP POLICY IF EXISTS "Users can view their own profile" ON profiles;

CREATE POLICY "Users view own profile" ON profiles
AS PERMISSIVE FOR SELECT TO authenticated
USING (auth.uid() = id);

-- Verificación
SELECT policyname, cmd, permissive
FROM pg_policies
WHERE tablename = 'profiles'
ORDER BY policyname;
