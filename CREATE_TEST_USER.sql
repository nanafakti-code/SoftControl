-- Script para crear un usuario de prueba en Supabase
-- Ejecutar en la consola SQL de Supabase

-- 1. Crear usuario en auth.users (si no existe)
-- Ir a Supabase -> Authentication -> Users -> Add user

-- Email: test@softcontrol.com
-- Password: Test1234! (o la que quieras)
-- Auto confirm user: activar

-- 2. Luego ejecutar este SQL en la consola SQL de Supabase:

INSERT INTO public.profiles (
    id,
    email,
    full_name,
    role,
    created_at,
    updated_at
)
VALUES (
    'USER_ID_FROM_AUTH', -- Reemplazar con el ID del usuario creado en auth
    'test@softcontrol.com',
    'Usuario Prueba',
    'superadmin',
    NOW(),
    NOW()
)
ON CONFLICT (id) DO UPDATE SET
    role = 'superadmin';
