-- ============================================
-- CONSULTAS ÚTILES PARA MINI CRM
-- ============================================
-- Este archivo contiene consultas SQL útiles para
-- administrar y mantener tu base de datos del CRM
-- ============================================

-- ============================================
-- 1. GESTIÓN DE USUARIOS Y ROLES
-- ============================================

-- Ver todos los usuarios con sus roles
SELECT 
    u.email,
    p.full_name,
    p.role,
    p.created_at
FROM auth.users u
LEFT JOIN profiles p ON u.id = p.id
ORDER BY p.created_at DESC;

-- Convertir un usuario en admin
UPDATE profiles 
SET role = 'admin' 
WHERE id = (
    SELECT id 
    FROM auth.users 
    WHERE email = 'usuario@ejemplo.com'  -- Reemplaza con el email del usuario
);

-- Convertir un usuario en staff
UPDATE profiles 
SET role = 'staff' 
WHERE id = (
    SELECT id 
    FROM auth.users 
    WHERE email = 'usuario@ejemplo.com'  -- Reemplaza con el email del usuario
);

-- Ver cuántos admins y staff hay
SELECT 
    role,
    COUNT(*) as total
FROM profiles
GROUP BY role;

-- ============================================
-- 2. ESTADÍSTICAS GENERALES
-- ============================================

-- Dashboard completo con todas las estadísticas
SELECT 
    (SELECT COUNT(*) FROM clients) as total_clientes,
    (SELECT COUNT(*) FROM products) as total_productos,
    (SELECT COUNT(*) FROM licenses WHERE status = 'activa') as licencias_activas,
    (SELECT COUNT(*) FROM licenses WHERE status = 'inactiva') as licencias_inactivas,
    (SELECT COUNT(*) FROM licenses WHERE status = 'pendiente_pago') as licencias_pendientes,
    (SELECT COUNT(*) FROM profiles) as total_usuarios;

-- Clientes creados por mes
SELECT 
    DATE_TRUNC('month', created_at) as mes,
    COUNT(*) as total_clientes
FROM clients
GROUP BY mes
ORDER BY mes DESC;

-- Licencias por estado
SELECT 
    status,
    COUNT(*) as cantidad,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as porcentaje
FROM licenses
GROUP BY status;

-- ============================================
-- 3. CONSULTAS DE CLIENTES
-- ============================================

-- Ver todos los clientes con información del creador
SELECT 
    c.id,
    c.name,
    c.email,
    c.phone,
    c.company,
    p.full_name as creado_por,
    c.created_at
FROM clients c
LEFT JOIN profiles p ON c.created_by = p.id
ORDER BY c.created_at DESC;

-- Clientes con más licencias
SELECT 
    c.name,
    c.email,
    COUNT(l.id) as total_licencias,
    COUNT(CASE WHEN l.status = 'activa' THEN 1 END) as licencias_activas
FROM clients c
LEFT JOIN licenses l ON c.id = l.client_id
GROUP BY c.id, c.name, c.email
ORDER BY total_licencias DESC;

-- Clientes sin licencias
SELECT 
    c.name,
    c.email,
    c.company,
    c.created_at
FROM clients c
LEFT JOIN licenses l ON c.id = l.client_id
WHERE l.id IS NULL
ORDER BY c.created_at DESC;

-- Buscar cliente por email o nombre
SELECT * FROM clients 
WHERE 
    LOWER(email) LIKE LOWER('%buscar%') 
    OR LOWER(name) LIKE LOWER('%buscar%')
ORDER BY created_at DESC;

-- ============================================
-- 4. CONSULTAS DE PRODUCTOS
-- ============================================

-- Ver todos los productos con estadísticas de uso
SELECT 
    p.name,
    p.description,
    p.price_one_payment,
    p.price_subscription,
    COUNT(l.id) as total_licencias,
    COUNT(CASE WHEN l.status = 'activa' THEN 1 END) as licencias_activas
FROM products p
LEFT JOIN licenses l ON p.id = l.product_id
GROUP BY p.id, p.name, p.description, p.price_one_payment, p.price_subscription
ORDER BY total_licencias DESC;

-- Productos más vendidos
SELECT 
    p.name,
    COUNT(l.id) as total_ventas,
    SUM(CASE 
        WHEN l.type = 'licencia_unica' THEN p.price_one_payment 
        ELSE p.price_subscription 
    END) as ingresos_estimados
FROM products p
INNER JOIN licenses l ON p.id = l.product_id
GROUP BY p.id, p.name
ORDER BY total_ventas DESC;

-- Productos sin licencias asignadas
SELECT 
    p.name,
    p.description,
    p.price_one_payment,
    p.price_subscription
FROM products p
LEFT JOIN licenses l ON p.id = l.product_id
WHERE l.id IS NULL;

-- ============================================
-- 5. CONSULTAS DE LICENCIAS
-- ============================================

-- Ver todas las licencias con detalles completos
SELECT 
    l.id,
    c.name as cliente,
    c.email as cliente_email,
    p.name as producto,
    l.type as tipo,
    l.start_date as inicio,
    l.end_date as fin,
    l.status as estado,
    l.created_at
FROM licenses l
INNER JOIN clients c ON l.client_id = c.id
INNER JOIN products p ON l.product_id = p.id
ORDER BY l.created_at DESC;

-- Licencias que expiran pronto (próximos 30 días)
SELECT 
    c.name as cliente,
    c.email,
    p.name as producto,
    l.end_date,
    l.end_date - CURRENT_DATE as dias_restantes
FROM licenses l
INNER JOIN clients c ON l.client_id = c.id
INNER JOIN products p ON l.product_id = p.id
WHERE 
    l.status = 'activa' 
    AND l.end_date IS NOT NULL
    AND l.end_date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '30 days'
ORDER BY l.end_date ASC;

-- Licencias vencidas que siguen activas
SELECT 
    c.name as cliente,
    c.email,
    p.name as producto,
    l.end_date,
    CURRENT_DATE - l.end_date as dias_vencida
FROM licenses l
INNER JOIN clients c ON l.client_id = c.id
INNER JOIN products p ON l.product_id = p.id
WHERE 
    l.status = 'activa' 
    AND l.end_date < CURRENT_DATE
ORDER BY l.end_date ASC;

-- Actualizar licencias vencidas a inactivas
UPDATE licenses 
SET status = 'inactiva' 
WHERE 
    status = 'activa' 
    AND end_date < CURRENT_DATE;

-- Licencias por tipo
SELECT 
    type,
    COUNT(*) as cantidad,
    COUNT(CASE WHEN status = 'activa' THEN 1 END) as activas
FROM licenses
GROUP BY type;

-- ============================================
-- 6. REPORTES FINANCIEROS
-- ============================================

-- Ingresos totales estimados (licencias activas)
SELECT 
    SUM(CASE 
        WHEN l.type = 'licencia_unica' THEN p.price_one_payment 
        ELSE p.price_subscription 
    END) as ingresos_totales,
    SUM(CASE 
        WHEN l.type = 'licencia_unica' THEN p.price_one_payment 
        ELSE 0 
    END) as ingresos_pagos_unicos,
    SUM(CASE 
        WHEN l.type = 'suscripción' THEN p.price_subscription 
        ELSE 0 
    END) as ingresos_mensuales_recurrentes
FROM licenses l
INNER JOIN products p ON l.product_id = p.id
WHERE l.status = 'activa';

-- Ingresos por producto
SELECT 
    p.name as producto,
    COUNT(l.id) as total_licencias,
    SUM(CASE 
        WHEN l.type = 'licencia_unica' THEN p.price_one_payment 
        ELSE p.price_subscription 
    END) as ingresos_totales
FROM products p
INNER JOIN licenses l ON p.id = l.product_id
WHERE l.status = 'activa'
GROUP BY p.id, p.name
ORDER BY ingresos_totales DESC;

-- ============================================
-- 7. MANTENIMIENTO Y LIMPIEZA
-- ============================================

-- Eliminar clientes sin licencias (¡CUIDADO!)
-- DELETE FROM clients 
-- WHERE id NOT IN (SELECT DISTINCT client_id FROM licenses);

-- Ver registros huérfanos (clientes sin creador)
SELECT * FROM clients WHERE created_by IS NULL;

-- Actualizar timestamps manualmente si es necesario
-- UPDATE clients SET updated_at = NOW() WHERE id = 'uuid-del-cliente';

-- Ver tamaño de las tablas
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- ============================================
-- 8. AUDITORÍA Y SEGURIDAD
-- ============================================

-- Ver todas las políticas RLS activas
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;

-- Verificar que RLS está habilitado en todas las tablas
SELECT 
    tablename,
    rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

-- Ver todos los triggers activos
SELECT 
    trigger_name,
    event_object_table,
    action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;

-- ============================================
-- 9. DATOS DE PRUEBA
-- ============================================

-- Insertar productos de ejemplo
INSERT INTO products (name, description, price_one_payment, price_subscription) VALUES
    ('Licencia Básica', 'Acceso básico a todas las funcionalidades', 99.99, 9.99),
    ('Licencia Pro', 'Acceso completo con soporte prioritario', 299.99, 29.99),
    ('Licencia Enterprise', 'Solución empresarial completa', 999.99, 99.99)
ON CONFLICT DO NOTHING;

-- Nota: Para insertar clientes y licencias de prueba, necesitas tener usuarios autenticados primero

-- ============================================
-- 10. BACKUP Y RESTAURACIÓN
-- ============================================

-- Exportar todos los clientes (ejecutar desde psql o herramienta externa)
-- COPY (SELECT * FROM clients) TO '/tmp/clients_backup.csv' WITH CSV HEADER;

-- Exportar todos los productos
-- COPY (SELECT * FROM products) TO '/tmp/products_backup.csv' WITH CSV HEADER;

-- Exportar todas las licencias
-- COPY (SELECT * FROM licenses) TO '/tmp/licenses_backup.csv' WITH CSV HEADER;

-- ============================================
-- FIN DE CONSULTAS ÚTILES
-- ============================================

-- NOTAS:
-- - Ejecuta estas consultas en el SQL Editor de Supabase
-- - Algunas consultas están comentadas porque son destructivas
-- - Reemplaza los valores de ejemplo con tus datos reales
-- - Siempre haz backup antes de ejecutar consultas destructivas
