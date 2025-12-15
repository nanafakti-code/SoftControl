/**
 * =============================================================================
 * AGREGAR COLUMNA client_id A LA TABLA licenses
 * =============================================================================
 */

-- Agregar columna client_id si no existe
ALTER TABLE licenses
ADD COLUMN IF NOT EXISTS client_id UUID REFERENCES public.clients(id) ON DELETE SET NULL;

-- Crear índice para mejor rendimiento
CREATE INDEX IF NOT EXISTS licenses_client_id_idx ON licenses(client_id);

-- Mostrar la estructura actualizada de la tabla
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'licenses'
ORDER BY ordinal_position;
