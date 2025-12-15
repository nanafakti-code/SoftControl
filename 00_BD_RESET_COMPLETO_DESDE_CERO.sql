    /**
    * =============================================================================
    * RECONSTRUCCIÓN COMPLETA DE LA BASE DE DATOS - DESDE CERO
    * =============================================================================
    * 
    * Arquitectura limpia, escalable y con RLS avanzado en PostgreSQL/Supabase
    * 
    * TABLAS:
    * ✅ profiles (usuarios del sistema)
    * ✅ subscription_plans (planes de suscripción)
    * ✅ user_subscriptions (suscripción activa de cada usuario)
    * ✅ products (productos de cada empresa)
    * ✅ licenses (licencias de productos)
    * ✅ clients (clientes de cada empresa)
    * 
    * =============================================================================
    */


    -- =============================================================================
    -- 🔴 PASO 1: LIMPIEZA - ELIMINAR TODO
    -- =============================================================================

    DROP TABLE IF EXISTS licenses CASCADE;
    DROP TABLE IF EXISTS products CASCADE;
    DROP TABLE IF EXISTS user_subscriptions CASCADE;
    DROP TABLE IF EXISTS subscription_plans CASCADE;
    DROP TABLE IF EXISTS clients CASCADE;
    DROP TABLE IF EXISTS profiles CASCADE;

    DROP TYPE IF EXISTS license_status CASCADE;
    DROP TYPE IF EXISTS subscription_status CASCADE;


    -- =============================================================================
    -- 🟢 PASO 2: CREAR TIPOS ENUM
    -- =============================================================================

    CREATE TYPE license_status AS ENUM ('active', 'inactive', 'expired', 'suspended');
    CREATE TYPE subscription_status AS ENUM ('active', 'cancelled', 'expired', 'paused');


    -- =============================================================================
    -- 🟢 PASO 3: CREAR TODAS LAS TABLAS
    -- =============================================================================

    /**
    * TABLA: profiles
    * Perfil de usuarios (vinculado con auth.users de Supabase)
    */
    CREATE TABLE profiles (
        id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
        email VARCHAR(255) NOT NULL UNIQUE,
        full_name VARCHAR(255),
        role VARCHAR(50) NOT NULL DEFAULT 'user',
        is_active BOOLEAN DEFAULT true,
        avatar_url TEXT,
        last_login TIMESTAMP WITH TIME ZONE,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        
        CONSTRAINT valid_email CHECK (email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}$')
    );

    CREATE INDEX idx_profiles_email ON profiles(email);
    CREATE INDEX idx_profiles_role ON profiles(role);
    CREATE INDEX idx_profiles_is_active ON profiles(is_active);
    CREATE INDEX idx_profiles_created_at ON profiles(created_at DESC);


    /**
    * TABLA: subscription_plans
    * Planes de suscripción disponibles
    */
    CREATE TABLE subscription_plans (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        name VARCHAR(50) NOT NULL UNIQUE,
        description TEXT,
        price_monthly DECIMAL(10,2) NOT NULL DEFAULT 0,
        max_products INT NOT NULL DEFAULT 5,
        max_clients INT NOT NULL DEFAULT 10,
        features JSONB DEFAULT '{}',
        is_active BOOLEAN DEFAULT true,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        
        CONSTRAINT valid_price CHECK (price_monthly >= 0),
        CONSTRAINT valid_limits CHECK (max_products > 0 AND max_clients > 0)
    );

    CREATE INDEX idx_subscription_plans_name ON subscription_plans(name);
    CREATE INDEX idx_subscription_plans_is_active ON subscription_plans(is_active);


    /**
    * TABLA: user_subscriptions
    * Suscripción actual de cada usuario
    */
    CREATE TABLE user_subscriptions (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        plan_id UUID NOT NULL REFERENCES subscription_plans(id) ON DELETE RESTRICT,
        status subscription_status NOT NULL DEFAULT 'active'::subscription_status,
        started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        ends_at TIMESTAMP WITH TIME ZONE,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
    );

    CREATE INDEX idx_user_subscriptions_user_id ON user_subscriptions(user_id);
    CREATE INDEX idx_user_subscriptions_status ON user_subscriptions(status);
    CREATE UNIQUE INDEX idx_unique_active_subscription ON user_subscriptions(user_id) 
    WHERE status = 'active'::subscription_status;


    /**
    * TABLA: products
    * Productos que puede crear cada empresa/usuario
    */
    CREATE TABLE products (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        name VARCHAR(255) NOT NULL,
        description TEXT,
        price DECIMAL(10,2) NOT NULL DEFAULT 0,
        sku VARCHAR(100) UNIQUE,
        is_active BOOLEAN DEFAULT true,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        
        CONSTRAINT valid_price CHECK (price >= 0)
    );

    CREATE INDEX idx_products_user_id ON products(user_id);
    CREATE INDEX idx_products_sku ON products(sku);
    CREATE INDEX idx_products_is_active ON products(is_active);
    CREATE INDEX idx_products_created_at ON products(created_at DESC);


    /**
    * TABLA: licenses
    * Licencias de productos emitidas a clientes
    */
    CREATE TABLE licenses (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
        license_key VARCHAR(255) NOT NULL UNIQUE,
        status license_status NOT NULL DEFAULT 'active'::license_status,
        customer_email VARCHAR(255),
        customer_name VARCHAR(255),
        expires_at TIMESTAMP WITH TIME ZONE,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        
        CONSTRAINT valid_dates CHECK (expires_at IS NULL OR expires_at > created_at)
    );

    CREATE INDEX idx_licenses_user_id ON licenses(user_id);
    CREATE INDEX idx_licenses_product_id ON licenses(product_id);
    CREATE INDEX idx_licenses_status ON licenses(status);
    CREATE INDEX idx_licenses_expires_at ON licenses(expires_at);
    CREATE INDEX idx_licenses_license_key ON licenses(license_key);


    /**
    * TABLA: clients
    * Clientes de cada empresa
    */
    CREATE TABLE clients (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        name VARCHAR(255) NOT NULL,
        email VARCHAR(255) NOT NULL,
        phone VARCHAR(20),
        company VARCHAR(255),
        notes TEXT,
        is_active BOOLEAN DEFAULT true,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
        
        CONSTRAINT valid_email CHECK (email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}$'),
        CONSTRAINT unique_email_per_user UNIQUE (user_id, email)
    );

    CREATE INDEX idx_clients_user_id ON clients(user_id);
    CREATE INDEX idx_clients_email ON clients(email);
    CREATE INDEX idx_clients_is_active ON clients(is_active);
    CREATE INDEX idx_clients_created_at ON clients(created_at DESC);


    -- =============================================================================
    -- 🔐 PASO 4: CREAR FUNCIONES HELPER
    -- =============================================================================

    CREATE OR REPLACE FUNCTION create_profile(
        p_id UUID,
        p_email VARCHAR,
        p_full_name VARCHAR,
        p_role VARCHAR
    )
    RETURNS TABLE(success BOOLEAN, message TEXT) AS $$
    BEGIN
        -- Insertar el perfil
        INSERT INTO profiles (id, email, full_name, role, is_active)
        VALUES (p_id, p_email, p_full_name, p_role, true);
        
        -- Si el rol es 'user' (empresa), crear también un registro en clients
        IF p_role = 'user' THEN
            INSERT INTO clients (user_id, name, email, company, is_active)
            VALUES (p_id, p_full_name, p_email, p_full_name, true);
        END IF;
        
        RETURN QUERY SELECT true::BOOLEAN, 'Perfil creado exitosamente'::TEXT;
    EXCEPTION WHEN OTHERS THEN
        RETURN QUERY SELECT false::BOOLEAN, SQLERRM::TEXT;
    END;
    $$ LANGUAGE plpgsql SECURITY DEFINER;

    -- =============================================================================
    -- 🔐 PASO 5: HABILITAR ROW LEVEL SECURITY
    -- =============================================================================

    ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
    ALTER TABLE subscription_plans ENABLE ROW LEVEL SECURITY;
    ALTER TABLE user_subscriptions ENABLE ROW LEVEL SECURITY;
    ALTER TABLE products ENABLE ROW LEVEL SECURITY;
    ALTER TABLE licenses ENABLE ROW LEVEL SECURITY;
    ALTER TABLE clients ENABLE ROW LEVEL SECURITY;


    -- =============================================================================
    -- 🛡️ PASO 6: CREAR POLÍTICAS RLS
    -- =============================================================================

    -- =====================
    -- POLÍTICAS: profiles
    -- =====================

    CREATE POLICY "Users can view their own profile" ON profiles
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (id = auth.uid());

    CREATE POLICY "Users can update their own profile" ON profiles
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (id = auth.uid())
    WITH CHECK (id = auth.uid());


    -- =====================
    -- POLÍTICAS: subscription_plans
    -- =====================

    CREATE POLICY "Authenticated users can view active plans" ON subscription_plans
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (is_active = true);


    -- =====================
    -- POLÍTICAS: user_subscriptions
    -- =====================

    CREATE POLICY "Users can view own subscriptions" ON user_subscriptions
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (user_id = auth.uid());

    CREATE POLICY "Users can create own subscriptions" ON user_subscriptions
    AS PERMISSIVE FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());

    CREATE POLICY "Users can update own subscriptions" ON user_subscriptions
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());


    -- =====================
    -- POLÍTICAS: products
    -- =====================

    CREATE POLICY "Authenticated users can view products" ON products
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (true);

    CREATE POLICY "Authenticated users can create products" ON products
    AS PERMISSIVE FOR INSERT TO authenticated
    WITH CHECK (true);

    CREATE POLICY "Users can update own products" ON products
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

    CREATE POLICY "Users can delete own products" ON products
    AS PERMISSIVE FOR DELETE TO authenticated
    USING (user_id = auth.uid());


    -- =====================
    -- POLÍTICAS: licenses
    -- =====================

    CREATE POLICY "Authenticated users can view licenses" ON licenses
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (true);

    CREATE POLICY "Authenticated users can create licenses" ON licenses
    AS PERMISSIVE FOR INSERT TO authenticated
    WITH CHECK (true);

    CREATE POLICY "Users can update own licenses" ON licenses
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

    CREATE POLICY "Users can delete own licenses" ON licenses
    AS PERMISSIVE FOR DELETE TO authenticated
    USING (user_id = auth.uid());


    -- =====================
    -- POLÍTICAS: clients
    -- =====================

    CREATE POLICY "Authenticated users can view clients" ON clients
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (true);

    CREATE POLICY "Authenticated users can create clients" ON clients
    AS PERMISSIVE FOR INSERT TO authenticated
    WITH CHECK (true);

    CREATE POLICY "Users can update own clients" ON clients
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

    CREATE POLICY "Users can delete own clients" ON clients
    AS PERMISSIVE FOR DELETE TO authenticated
    USING (user_id = auth.uid());


    -- =============================================================================
    -- 📦 PASO 7: INSERTAR DATOS POR DEFECTO
    -- =============================================================================

    INSERT INTO subscription_plans (name, description, price_monthly, max_products, max_clients, features, is_active)
    VALUES
    (
        'Free',
        'Plan gratuito para empezar',
        0.00,
        5,
        10,
        jsonb_build_object(
            'support', 'community',
            'api_access', false,
            'advanced_analytics', false,
            'custom_domain', false
        ),
        true
    ),
    (
        'Basic',
        'Para pequeños negocios',
        29.99,
        50,
        100,
        jsonb_build_object(
            'support', 'email',
            'api_access', true,
            'advanced_analytics', false,
            'custom_domain', false
        ),
        true
    ),
    (
        'Pro',
        'Para empresas medianas',
        99.99,
        500,
        1000,
        jsonb_build_object(
            'support', 'priority',
            'api_access', true,
            'advanced_analytics', true,
            'custom_domain', true
        ),
        true
    ),
    (
        'Enterprise',
        'Para grandes empresas',
        0.00,
        999999,
        999999,
        jsonb_build_object(
            'support', '24/7',
            'api_access', true,
            'advanced_analytics', true,
            'custom_domain', true,
            'sso', true,
            'dedicated_account', true
        ),
        true
    );


    -- =============================================================================
    -- ✅ PASO 8: VERIFICACIÓN FINAL
    -- =============================================================================

    -- Ver todas las tablas creadas
    SELECT table_name FROM information_schema.tables 
    WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
    ORDER BY table_name;

