-- Permitir que admins/staff vean datos de cualquier usuario

-- 1. FIJAR POLÍTICA user_subscriptions - SELECT
DROP POLICY IF EXISTS "Users can view own subscriptions" ON user_subscriptions;

CREATE POLICY "Users can view subscriptions"
    ON user_subscriptions
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (
        user_id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );

-- 2. FIJAR POLÍTICA licenses - SELECT
DROP POLICY IF EXISTS "Authenticated users can view licenses" ON licenses;

CREATE POLICY "Authenticated users can view licenses"
    ON licenses
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (
        user_id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );

-- 3. FIJAR POLÍTICA products - SELECT (si existe similar)
DROP POLICY IF EXISTS "Users can view own products" ON products;

CREATE POLICY "Users can view products"
    ON products
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (
        user_id = auth.uid() OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND role IN ('superadmin', 'staff', 'admin')
        )
    );
