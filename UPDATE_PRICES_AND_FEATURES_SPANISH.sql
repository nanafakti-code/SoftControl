/**
 * =============================================================================
 * ACTUALIZAR PRECIOS Y CARACTERÍSTICAS EN ESPAÑOL
 * =============================================================================
 */

-- Actualizar Free Plan
UPDATE subscription_plans 
SET 
  price_monthly = 0,
  features = jsonb_build_object(
    'Acceso_CRM', true,
    'Soporte', 'Community',
    'API_Llamadas', '10k/mes',
    'Usuarios', 1
  )
WHERE name = 'free';

-- Actualizar Professional Plan
UPDATE subscription_plans 
SET 
  price_monthly = 29.99,
  features = jsonb_build_object(
    'Acceso_CRM', true,
    'Soporte', 'Email',
    'API_Llamadas', '100k/mes',
    'Usuarios', 5,
    'Integraciones', true,
    'Analytics', true
  )
WHERE name = 'professional';

-- Actualizar Business Plan
UPDATE subscription_plans 
SET 
  price_monthly = 49.99,
  features = jsonb_build_object(
    'SSO', true,
    'Soporte', 'Prioritario',
    'API_Llamadas', '1M/mes',
    'Usuarios_Ilimitados', true,
    'Dominio_Personalizado', true,
    'Analytics_Avanzado', true,
    'Integraciones', true
  )
WHERE name = 'business';

-- Actualizar Enterprise Plan
UPDATE subscription_plans 
SET 
  price_monthly = 99.99,
  features = jsonb_build_object(
    'SSO', true,
    'Soporte', '24/7',
    'API_Llamadas', 'Ilimitadas',
    'Usuarios_Ilimitados', true,
    'Dominio_Personalizado', true,
    'Analytics_Avanzado', true,
    'Integraciones', true,
    'Webhook_Support', true,
    'Cuenta_Dedicada', true
  )
WHERE name = 'enterprise';

-- Verificar cambios
SELECT id, name, price_monthly, features FROM subscription_plans WHERE is_active = true ORDER BY sort_order;
