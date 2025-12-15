-- =============================================================================
-- FIX: CREAR FUNCIÓN SQL PARA OBTENER ROL (BYPASS RLS)
-- =============================================================================
--
-- Problema: Las RLS recursivas están bloqueando las consultas
-- Solución: Crear una función SECURITY DEFINER que bypass las RLS

-- Primero, simplificar las políticas de profiles
DROP POLICY IF EXISTS "Superadmin view all profiles" ON profiles;
DROP POLICY IF EXISTS "Users view own profile" ON profiles;
DROP POLICY IF EXISTS "Superadmin can update all profiles" ON profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON profiles;

-- Crear políticas simples sin recursión
CREATE POLICY "authenticated_select" ON profiles
AS PERMISSIVE FOR SELECT TO authenticated
USING (true);

CREATE POLICY "authenticated_update_own" ON profiles
AS PERMISSIVE FOR UPDATE TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- Crear función para obtener el rol de forma segura (bypasa RLS)
CREATE OR REPLACE FUNCTION get_user_role(p_user_id UUID)
RETURNS TEXT
LANGUAGE SQL
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT role FROM profiles WHERE id = p_user_id LIMIT 1;
$$;

-- Dar permisos de ejecución a usuarios autenticados
GRANT EXECUTE ON FUNCTION get_user_role(UUID) TO authenticated;

-- Verificación final
SELECT policyname, cmd, permissive
FROM pg_policies
WHERE tablename = 'profiles'
ORDER BY policyname;
