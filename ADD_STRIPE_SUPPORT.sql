/**
 * =============================================================================
 * AGREGAR SOPORTE PARA STRIPE EN user_subscriptions
 * =============================================================================
 * 
 * Cambios:
 * 1. Agregar columna stripe_subscription_id para rastrear suscripciones en Stripe
 * 2. Agregar stripe_customer_id para rastrear cliente en Stripe
 * 3. Agregar precio pagado para mantener histórico
 * 
 * =============================================================================
 */

-- Paso 1: Agregar columnas Stripe si no existen
ALTER TABLE user_subscriptions
ADD COLUMN IF NOT EXISTS stripe_subscription_id VARCHAR(255),
ADD COLUMN IF NOT EXISTS stripe_customer_id VARCHAR(255),
ADD COLUMN IF NOT EXISTS amount_paid DECIMAL(10,2);

-- Paso 2: Crear índices para búsquedas Stripe
CREATE INDEX IF NOT EXISTS idx_user_subscriptions_stripe_sub ON user_subscriptions(stripe_subscription_id);
CREATE INDEX IF NOT EXISTS idx_user_subscriptions_stripe_cust ON user_subscriptions(stripe_customer_id);

-- Paso 3: Verificar cambios
SELECT 
  id,
  user_id,
  plan_id,
  status,
  stripe_subscription_id,
  stripe_customer_id,
  amount_paid,
  started_at,
  created_at
FROM user_subscriptions
LIMIT 5;
