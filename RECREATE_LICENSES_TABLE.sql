/**
 * =============================================================================
 * RECREAR TABLA LICENSES DESDE CERO
 * =============================================================================
 */

-- 1. ELIMINAR TABLA ANTERIOR (CON TODAS SUS POLÍTICAS)
DROP TABLE IF EXISTS licenses CASCADE;

-- 2. CREAR LA TABLA LICENSES CON LA ESTRUCTURA CORRECTA
CREATE TABLE public.licenses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
    license_key VARCHAR(255) NOT NULL UNIQUE,
    status VARCHAR(50) NOT NULL DEFAULT 'activa' CHECK (status IN ('activa', 'inactiva', 'pendiente_pago', 'expirada', 'suspendida')),
    customer_email VARCHAR(255),
    customer_name VARCHAR(255),
    expires_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- 3. CREAR ÍNDICES PARA MEJOR RENDIMIENTO
CREATE INDEX licenses_user_id_idx ON licenses(user_id);
CREATE INDEX licenses_product_id_idx ON licenses(product_id);
CREATE INDEX licenses_status_idx ON licenses(status);
CREATE INDEX licenses_license_key_idx ON licenses(license_key);
CREATE INDEX licenses_expires_at_idx ON licenses(expires_at);

-- 4. CREAR FUNCIÓN PARA ACTUALIZAR updated_at
CREATE OR REPLACE FUNCTION update_licenses_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 5. CREAR TRIGGER PARA actualizar updated_at
DROP TRIGGER IF EXISTS licenses_updated_at_trigger ON licenses;
CREATE TRIGGER licenses_updated_at_trigger
    BEFORE UPDATE ON licenses
    FOR EACH ROW
    EXECUTE FUNCTION update_licenses_updated_at();

-- 6. HABILITAR RLS
ALTER TABLE licenses ENABLE ROW LEVEL SECURITY;

-- 7. CREAR POLÍTICAS RLS - SELECT
CREATE POLICY "licenses_select_policy"
    ON licenses
    FOR SELECT
    USING (
        -- El usuario ve sus propias licencias
        user_id = auth.uid()
        OR
        -- O es un administrador/staff (acceden por JWT role claim)
        auth.jwt() ->> 'user_role' IN ('superadmin', 'staff', 'admin')
    );

-- 8. CREAR POLÍTICAS RLS - INSERT
CREATE POLICY "licenses_insert_policy"
    ON licenses
    FOR INSERT
    WITH CHECK (
        -- Solo pueden insertar licencias propias
        user_id = auth.uid()
    );

-- 9. CREAR POLÍTICAS RLS - UPDATE
CREATE POLICY "licenses_update_policy"
    ON licenses
    FOR UPDATE
    USING (
        -- Pueden actualizar propias licencias o admins todo
        user_id = auth.uid()
        OR
        auth.jwt() ->> 'user_role' IN ('superadmin', 'staff', 'admin')
    )
    WITH CHECK (
        user_id = auth.uid()
        OR
        auth.jwt() ->> 'user_role' IN ('superadmin', 'staff', 'admin')
    );

-- 10. CREAR POLÍTICAS RLS - DELETE
CREATE POLICY "licenses_delete_policy"
    ON licenses
    FOR DELETE
    USING (
        -- Pueden eliminar propias licencias o admins todo
        user_id = auth.uid()
        OR
        auth.jwt() ->> 'user_role' IN ('superadmin', 'staff', 'admin')
    );

-- 11. VERIFICAR QUE TODO ESTÁ CORRECTO
SELECT 
    'Tabla licenses' as verificacion,
    count(*) as num_columnas
FROM information_schema.columns 
WHERE table_name = 'licenses'
GROUP BY table_name;

-- 12. MOSTRAR TODAS LAS POLÍTICAS CREADAS
SELECT schemaname, tablename, policyname, qual, with_check 
FROM pg_policies 
WHERE tablename = 'licenses' 
ORDER BY policyname;
