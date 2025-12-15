-- ============================================
-- MINI CRM - DATABASE MIGRATION SCRIPT
-- ============================================
-- Este script crea todas las tablas necesarias y configura
-- las políticas RLS (Row Level Security) para un sistema
-- CRM completo con Supabase
-- ============================================

-- ============================================
-- 1. HABILITAR EXTENSIONES
-- ============================================

-- Habilitar extensión UUID para generar IDs únicos
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 2. ELIMINAR TABLAS EXISTENTES (SI EXISTEN)
-- ============================================
-- ADVERTENCIA: Esto eliminará todos los datos existentes
-- Comenta estas líneas si quieres preservar datos

DROP TABLE IF EXISTS licenses CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS profiles CASCADE;

-- ============================================
-- 3. CREAR TABLAS
-- ============================================

-- Tabla: profiles
-- Almacena información adicional de los usuarios autenticados
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    role TEXT NOT NULL DEFAULT 'staff' CHECK (role IN ('admin', 'staff')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla: clients
-- Almacena información de los clientes del CRM
CREATE TABLE clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT,
    company TEXT,
    created_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla: products
-- Catálogo de productos/servicios ofrecidos
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT,
    price_one_payment DECIMAL(10, 2),
    price_subscription DECIMAL(10, 2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla: licenses
-- Gestión de licencias asignadas a clientes
CREATE TABLE licenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('licencia_unica', 'suscripción')),
    start_date DATE NOT NULL,
    end_date DATE,
    status TEXT NOT NULL DEFAULT 'pendiente_pago' CHECK (status IN ('activa', 'inactiva', 'pendiente_pago')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 4. CREAR ÍNDICES PARA MEJORAR RENDIMIENTO
-- ============================================

-- Índices para búsquedas frecuentes
CREATE INDEX idx_clients_created_by ON clients(created_by);
CREATE INDEX idx_clients_email ON clients(email);
CREATE INDEX idx_licenses_client_id ON licenses(client_id);
CREATE INDEX idx_licenses_product_id ON licenses(product_id);
CREATE INDEX idx_licenses_status ON licenses(status);

-- ============================================
-- 5. HABILITAR ROW LEVEL SECURITY (RLS)
-- ============================================

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE licenses ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 6. POLÍTICAS RLS - PROFILES
-- ============================================

-- Los usuarios pueden ver su propio perfil
CREATE POLICY "Users can view own profile"
    ON profiles
    FOR SELECT
    USING (auth.uid() = id);

-- Los usuarios pueden actualizar su propio perfil
CREATE POLICY "Users can update own profile"
    ON profiles
    FOR UPDATE
    USING (auth.uid() = id);

-- Los usuarios pueden insertar su propio perfil
CREATE POLICY "Users can insert own profile"
    ON profiles
    FOR INSERT
    WITH CHECK (auth.uid() = id);

-- Los usuarios autenticados pueden ver todos los perfiles (para referencias)
CREATE POLICY "Authenticated users can view all profiles"
    ON profiles
    FOR SELECT
    USING (auth.role() = 'authenticated');

-- ============================================
-- 7. POLÍTICAS RLS - CLIENTS
-- ============================================

-- Todos los usuarios autenticados pueden ver clientes
CREATE POLICY "Authenticated users can view clients"
    ON clients
    FOR SELECT
    USING (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden crear clientes
CREATE POLICY "Authenticated users can create clients"
    ON clients
    FOR INSERT
    WITH CHECK (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden actualizar clientes
CREATE POLICY "Authenticated users can update clients"
    ON clients
    FOR UPDATE
    USING (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden eliminar clientes
CREATE POLICY "Authenticated users can delete clients"
    ON clients
    FOR DELETE
    USING (auth.role() = 'authenticated');

-- ============================================
-- 8. POLÍTICAS RLS - PRODUCTS
-- ============================================

-- Todos los usuarios autenticados pueden ver productos
CREATE POLICY "Authenticated users can view products"
    ON products
    FOR SELECT
    USING (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden crear productos
CREATE POLICY "Authenticated users can create products"
    ON products
    FOR INSERT
    WITH CHECK (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden actualizar productos
CREATE POLICY "Authenticated users can update products"
    ON products
    FOR UPDATE
    USING (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden eliminar productos
CREATE POLICY "Authenticated users can delete products"
    ON products
    FOR DELETE
    USING (auth.role() = 'authenticated');

-- ============================================
-- 9. POLÍTICAS RLS - LICENSES
-- ============================================

-- Todos los usuarios autenticados pueden ver licencias
CREATE POLICY "Authenticated users can view licenses"
    ON licenses
    FOR SELECT
    USING (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden crear licencias
CREATE POLICY "Authenticated users can create licenses"
    ON licenses
    FOR INSERT
    WITH CHECK (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden actualizar licencias
CREATE POLICY "Authenticated users can update licenses"
    ON licenses
    FOR UPDATE
    USING (auth.role() = 'authenticated');

-- Todos los usuarios autenticados pueden eliminar licencias
CREATE POLICY "Authenticated users can delete licenses"
    ON licenses
    FOR DELETE
    USING (auth.role() = 'authenticated');

-- ============================================
-- 10. FUNCIONES Y TRIGGERS
-- ============================================

-- Función para actualizar el campo updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers para actualizar updated_at en cada tabla
CREATE TRIGGER update_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_clients_updated_at
    BEFORE UPDATE ON clients
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at
    BEFORE UPDATE ON products
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_licenses_updated_at
    BEFORE UPDATE ON licenses
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Función para crear automáticamente un perfil cuando se registra un usuario
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, role)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email),
        COALESCE(NEW.raw_user_meta_data->>'role', 'staff')
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger para crear perfil automáticamente al registrar usuario
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- ============================================
-- 11. DATOS DE EJEMPLO (OPCIONAL)
-- ============================================
-- Descomenta las siguientes líneas para insertar datos de prueba

/*
-- Insertar productos de ejemplo
INSERT INTO products (name, description, price_one_payment, price_subscription) VALUES
    ('Licencia Básica', 'Acceso básico a todas las funcionalidades', 99.99, 9.99),
    ('Licencia Pro', 'Acceso completo con soporte prioritario', 299.99, 29.99),
    ('Licencia Enterprise', 'Solución empresarial completa', 999.99, 99.99);

-- Nota: Los clientes y licencias deben crearse después de tener usuarios autenticados
*/

-- ============================================
-- 12. VERIFICACIÓN
-- ============================================

-- Verificar que todas las tablas se crearon correctamente
DO $$
BEGIN
    RAISE NOTICE 'Verificando tablas creadas...';
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'profiles') THEN
        RAISE NOTICE '✓ Tabla profiles creada';
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'clients') THEN
        RAISE NOTICE '✓ Tabla clients creada';
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'products') THEN
        RAISE NOTICE '✓ Tabla products creada';
    END IF;
    
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'licenses') THEN
        RAISE NOTICE '✓ Tabla licenses creada';
    END IF;
    
    RAISE NOTICE '✓ Migración completada exitosamente';
END $$;

-- ============================================
-- FIN DEL SCRIPT DE MIGRACIÓN
-- ============================================

-- INSTRUCCIONES DE USO:
-- 1. Abre el SQL Editor en tu proyecto de Supabase
-- 2. Copia y pega este script completo
-- 3. Ejecuta el script
-- 4. Verifica que todas las tablas y políticas se crearon correctamente
-- 5. Crea tu primer usuario desde la interfaz de autenticación de Supabase
-- 6. El perfil se creará automáticamente gracias al trigger

-- NOTAS IMPORTANTES:
-- - Este script elimina las tablas existentes si ya existen
-- - Todas las tablas tienen RLS habilitado para seguridad
-- - Los usuarios autenticados tienen acceso completo (puedes modificar esto según necesites)
-- - El campo updated_at se actualiza automáticamente en cada modificación
-- - Los perfiles se crean automáticamente cuando se registra un nuevo usuario
