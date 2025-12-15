-- Función SECURITY DEFINER para crear perfiles
-- Esta función permite crear un perfil en la tabla 'profiles' desde el cliente
-- sin necesidad de permisos directos en la tabla

-- Eliminar la función anterior si existe (resuelve conflicto de firmas)
DROP FUNCTION IF EXISTS public.create_profile(UUID, character varying, character varying, character varying) CASCADE;
DROP FUNCTION IF EXISTS public.create_profile(UUID, TEXT, TEXT, TEXT) CASCADE;

CREATE OR REPLACE FUNCTION create_profile(
    p_id UUID,
    p_email TEXT,
    p_full_name TEXT,
    p_role TEXT
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_result JSON;
BEGIN
    -- Insertar el perfil
    INSERT INTO profiles (id, email, full_name, role, created_at)
    VALUES (
        p_id,
        p_email,
        p_full_name,
        COALESCE(p_role, 'user'),
        NOW()
    )
    ON CONFLICT (id) DO UPDATE SET
        email = p_email,
        full_name = p_full_name,
        role = COALESCE(p_role, 'user'),
        updated_at = NOW();

    -- Retornar el resultado
    SELECT json_build_object(
        'id', id,
        'email', email,
        'full_name', full_name,
        'role', role
    ) INTO v_result
    FROM profiles
    WHERE id = p_id;

    RETURN v_result;

EXCEPTION WHEN OTHERS THEN
    RAISE EXCEPTION 'Error al crear perfil: %', SQLERRM;
END;
$$;

-- Dar permisos de ejecución a los usuarios autenticados
GRANT EXECUTE ON FUNCTION create_profile(UUID, TEXT, TEXT, TEXT) TO authenticated, anon;

-- Verificar que la tabla 'profiles' existe y tiene las columnas correctas
-- Ejecutar esto si la tabla no existe:
/*
CREATE TABLE IF NOT EXISTS profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT,
    full_name TEXT,
    role TEXT DEFAULT 'user',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(email)
);

-- Habilitar RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Políticas de seguridad
CREATE POLICY "Users can view their own profile" ON profiles
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Superadmins can view all profiles" ON profiles
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid() AND profiles.role = 'superadmin'
        )
    );
*/
