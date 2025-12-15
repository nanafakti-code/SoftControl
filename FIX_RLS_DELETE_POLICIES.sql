-- Permitir a admins/staff eliminar usuarios y sus datos

-- 1. RLS PARA DELETE EN user_subscriptions
DROP POLICY IF EXISTS "Users can delete own subscriptions" ON user_subscriptions;

CREATE POLICY "Users can delete subscriptions"
    ON user_subscriptions
    AS PERMISSIVE
    FOR DELETE
    TO authenticated
    USING (
        user_id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );

-- 2. RLS PARA DELETE EN licenses
DROP POLICY IF EXISTS "Authenticated users can delete licenses" ON licenses;

CREATE POLICY "Authenticated users can delete licenses"
    ON licenses
    AS PERMISSIVE
    FOR DELETE
    TO authenticated
    USING (
        user_id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );

-- 3. RLS PARA DELETE EN products
DROP POLICY IF EXISTS "Users can delete own products" ON products;

CREATE POLICY "Users can delete products"
    ON products
    AS PERMISSIVE
    FOR DELETE
    TO authenticated
    USING (
        user_id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );

-- 4. RLS PARA DELETE EN clients
DROP POLICY IF EXISTS "Authenticated users can delete clients" ON clients;

CREATE POLICY "Authenticated users can delete clients"
    ON clients
    AS PERMISSIVE
    FOR DELETE
    TO authenticated
    USING (
        user_id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );

-- 5. RLS PARA DELETE EN profiles
DROP POLICY IF EXISTS "Authenticated users can delete profiles" ON profiles;

CREATE POLICY "Authenticated users can delete profiles"
    ON profiles
    AS PERMISSIVE
    FOR DELETE
    TO authenticated
    USING (
        id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );
