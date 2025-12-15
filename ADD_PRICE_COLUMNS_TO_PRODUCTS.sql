-- Agregar columnas de precios a la tabla products si no existen

ALTER TABLE products
ADD COLUMN IF NOT EXISTS price_one_payment DECIMAL(10, 2),
ADD COLUMN IF NOT EXISTS price_subscription DECIMAL(10, 2);

-- Verificar la estructura de la tabla
-- Si necesitas ver todas las columnas, ejecuta:
-- SELECT * FROM information_schema.columns WHERE table_name = 'products';
