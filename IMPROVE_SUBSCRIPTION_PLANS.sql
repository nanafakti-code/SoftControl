/**
 * =============================================================================
 * MEJORAR PLANES DE SUSCRIPCIÓN
 * =============================================================================
 * 
 * Cambios:
 * 1. Agregar columna sort_order para ordenar planes correctamente
 * 2. Reordenar planes: Free (0) -> Professional (1) -> Business (2) -> Enterprise (3)
 * 3. Mejorar características de cada plan
 * 4. Agregar display_name para mayor claridad
 * 
 * =============================================================================
 */

-- Paso 1: Agregar columnas si no existen
ALTER TABLE subscription_plans 
ADD COLUMN IF NOT EXISTS sort_order INT DEFAULT 0,
ADD COLUMN IF NOT EXISTS display_name VARCHAR(100);

-- Paso 2: Actualizar display_name para planes existentes
UPDATE subscription_plans SET display_name = 'Free Plan' WHERE name = 'Free';
UPDATE subscription_plans SET display_name = 'Professional Plan' WHERE name = 'Basic';
UPDATE subscription_plans SET display_name = 'Business Plan' WHERE name = 'Pro';
UPDATE subscription_plans SET display_name = 'Enterprise Plan' WHERE name = 'Enterprise';

-- Paso 3: Actualizar sort_order y reordenar planes
UPDATE subscription_plans SET 
  sort_order = 0,
  name = 'free',
  description = 'Plan gratuito perfecto para empezar'
WHERE LOWER(name) = 'free';

UPDATE subscription_plans SET 
  sort_order = 1,
  name = 'professional',
  description = 'Para pequeños negocios y startups',
  price_monthly = 29.99
WHERE LOWER(name) = 'basic';

UPDATE subscription_plans SET 
  sort_order = 2,
  name = 'business',
  description = 'Para empresas en crecimiento',
  price_monthly = 99.99
WHERE LOWER(name) = 'pro';

UPDATE subscription_plans SET 
  sort_order = 3,
  name = 'enterprise',
  description = 'Solución completa para grandes empresas',
  price_monthly = 0.00  -- Contactar para precio
WHERE LOWER(name) = 'enterprise';

-- Paso 4: Mejorar características de cada plan
UPDATE subscription_plans SET 
  features = jsonb_build_object(
    'support', 'community',
    'api_access', false,
    'advanced_analytics', false,
    'custom_domain', false,
    'max_users', 1,
    'max_api_calls', '10k/month'
  )
WHERE LOWER(name) = 'free';

UPDATE subscription_plans SET 
  features = jsonb_build_object(
    'support', 'email',
    'api_access', true,
    'advanced_analytics', false,
    'custom_domain', false,
    'max_users', 5,
    'max_api_calls', '100k/month',
    'sso', false
  )
WHERE LOWER(name) = 'professional';

UPDATE subscription_plans SET 
  features = jsonb_build_object(
    'support', 'priority',
    'api_access', true,
    'advanced_analytics', true,
    'custom_domain', true,
    'max_users', 25,
    'max_api_calls', '1M/month',
    'sso', true
  )
WHERE LOWER(name) = 'business';

UPDATE subscription_plans SET 
  features = jsonb_build_object(
    'support', '24/7',
    'api_access', true,
    'advanced_analytics', true,
    'custom_domain', true,
    'max_users', 'unlimited',
    'max_api_calls', 'unlimited',
    'sso', true,
    'dedicated_account', true,
    'webhook_support', true
  )
WHERE LOWER(name) = 'enterprise';

-- Paso 5: Actualizar índice y orden por defecto
CREATE INDEX IF NOT EXISTS idx_subscription_plans_sort_order ON subscription_plans(sort_order);

-- Verificar cambios
SELECT 
  id,
  name,
  display_name,
  price_monthly,
  sort_order,
  features,
  is_active
FROM subscription_plans
ORDER BY sort_order ASC;
