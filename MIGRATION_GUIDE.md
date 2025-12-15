# 🗄️ Guía de Migración de Base de Datos - Mini CRM

Esta guía te ayudará a configurar tu nueva base de datos de Supabase con todas las tablas y políticas de seguridad necesarias para el Mini CRM.

## 📋 Contenido

1. [Preparación](#preparación)
2. [Ejecutar la Migración](#ejecutar-la-migración)
3. [Verificación](#verificación)
4. [Configuración Inicial](#configuración-inicial)
5. [Solución de Problemas](#solución-de-problemas)

---

## 🚀 Preparación

### Requisitos Previos

- ✅ Cuenta de Supabase activa
- ✅ Proyecto de Supabase creado (nuevo o existente)
- ✅ Acceso al SQL Editor de Supabase

### ⚠️ IMPORTANTE

El script `database_migration.sql` **eliminará todas las tablas existentes** si ya existen. Si tienes datos que quieres preservar:

1. Haz un backup de tu base de datos actual
2. Comenta las líneas de `DROP TABLE` en el script (líneas 18-21)

---

## 🔧 Ejecutar la Migración

### Paso 1: Acceder al SQL Editor

1. Abre tu proyecto en [Supabase Dashboard](https://app.supabase.com)
2. Ve a la sección **SQL Editor** en el menú lateral
3. Haz clic en **New Query**

### Paso 2: Ejecutar el Script

1. Abre el archivo `database_migration.sql`
2. Copia **todo el contenido** del archivo
3. Pégalo en el SQL Editor de Supabase
4. Haz clic en **Run** (o presiona `Ctrl + Enter`)

### Paso 3: Esperar la Ejecución

El script creará:
- ✅ 4 tablas principales (`profiles`, `clients`, `products`, `licenses`)
- ✅ Índices para mejorar el rendimiento
- ✅ Políticas RLS (Row Level Security) para cada tabla
- ✅ Triggers para actualización automática de timestamps
- ✅ Función para crear perfiles automáticamente

---

## ✅ Verificación

### Verificar Tablas Creadas

1. Ve a **Table Editor** en Supabase
2. Deberías ver las siguientes tablas:
   - `profiles`
   - `clients`
   - `products`
   - `licenses`

### Verificar Políticas RLS

1. Ve a **Authentication** → **Policies**
2. Verifica que cada tabla tenga políticas activas:
   - **profiles**: 4 políticas
   - **clients**: 4 políticas (SELECT, INSERT, UPDATE, DELETE)
   - **products**: 4 políticas (SELECT, INSERT, UPDATE, DELETE)
   - **licenses**: 4 políticas (SELECT, INSERT, UPDATE, DELETE)

### Verificar Triggers

Ejecuta esta consulta en el SQL Editor para verificar los triggers:

```sql
SELECT 
    trigger_name, 
    event_object_table 
FROM information_schema.triggers 
WHERE trigger_schema = 'public';
```

Deberías ver:
- `update_profiles_updated_at`
- `update_clients_updated_at`
- `update_products_updated_at`
- `update_licenses_updated_at`
- `on_auth_user_created`

---

## 🎯 Configuración Inicial

### 1. Crear tu Primer Usuario Admin

#### Opción A: Desde Supabase Dashboard

1. Ve a **Authentication** → **Users**
2. Haz clic en **Add user** → **Create new user**
3. Ingresa:
   - Email: tu email
   - Password: tu contraseña
   - Auto Confirm User: ✅ Activado
4. Haz clic en **Create user**

#### Opción B: Desde la Aplicación

1. Usa el formulario de registro de tu aplicación
2. El perfil se creará automáticamente

### 2. Convertir Usuario en Admin

Por defecto, todos los usuarios se crean como `staff`. Para convertir un usuario en `admin`:

```sql
-- Reemplaza 'tu-email@ejemplo.com' con el email del usuario
UPDATE profiles 
SET role = 'admin' 
WHERE id = (
    SELECT id 
    FROM auth.users 
    WHERE email = 'tu-email@ejemplo.com'
);
```

### 3. Agregar Datos de Ejemplo (Opcional)

Si quieres agregar productos de ejemplo:

```sql
INSERT INTO products (name, description, price_one_payment, price_subscription) VALUES
    ('Licencia Básica', 'Acceso básico a todas las funcionalidades', 99.99, 9.99),
    ('Licencia Pro', 'Acceso completo con soporte prioritario', 299.99, 29.99),
    ('Licencia Enterprise', 'Solución empresarial completa', 999.99, 99.99);
```

---

## 🔐 Estructura de Seguridad (RLS)

### Políticas Implementadas

Todas las políticas permiten acceso completo a usuarios **autenticados**:

| Tabla | SELECT | INSERT | UPDATE | DELETE |
|-------|--------|--------|--------|--------|
| profiles | ✅ | ✅ | ✅ | ❌ |
| clients | ✅ | ✅ | ✅ | ✅ |
| products | ✅ | ✅ | ✅ | ✅ |
| licenses | ✅ | ✅ | ✅ | ✅ |

### Personalizar Políticas (Opcional)

Si quieres que solo los `admin` puedan eliminar datos, puedes modificar las políticas:

```sql
-- Ejemplo: Solo admins pueden eliminar clientes
DROP POLICY "Authenticated users can delete clients" ON clients;

CREATE POLICY "Only admins can delete clients"
    ON clients
    FOR DELETE
    USING (
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE profiles.id = auth.uid() 
            AND profiles.role = 'admin'
        )
    );
```

---

## 🛠️ Solución de Problemas

### Error: "relation does not exist"

**Causa**: Las tablas no se crearon correctamente.

**Solución**:
1. Verifica que ejecutaste todo el script
2. Revisa los mensajes de error en el SQL Editor
3. Intenta ejecutar el script nuevamente

### Error: "permission denied"

**Causa**: Problemas con las políticas RLS.

**Solución**:
1. Verifica que estás autenticado en la aplicación
2. Revisa que las políticas RLS estén activas
3. Ejecuta esta consulta para verificar:
   ```sql
   SELECT tablename, rowsecurity 
   FROM pg_tables 
   WHERE schemaname = 'public';
   ```

### Los perfiles no se crean automáticamente

**Causa**: El trigger `on_auth_user_created` no está funcionando.

**Solución**:
1. Verifica que el trigger existe:
   ```sql
   SELECT * FROM information_schema.triggers 
   WHERE trigger_name = 'on_auth_user_created';
   ```
2. Si no existe, ejecuta solo la sección de triggers del script de migración

### Error: "duplicate key value violates unique constraint"

**Causa**: Intentas insertar datos duplicados.

**Solución**:
1. Verifica que no estés insertando el mismo email dos veces en clientes
2. Revisa los IDs únicos en las tablas

---

## 📊 Esquema de la Base de Datos

### Tabla: profiles

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | UUID | ID del usuario (referencia a auth.users) |
| full_name | TEXT | Nombre completo del usuario |
| role | TEXT | Rol: 'admin' o 'staff' |
| created_at | TIMESTAMP | Fecha de creación |
| updated_at | TIMESTAMP | Última actualización |

### Tabla: clients

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | UUID | ID único del cliente |
| name | TEXT | Nombre del cliente |
| email | TEXT | Email del cliente |
| phone | TEXT | Teléfono (opcional) |
| company | TEXT | Empresa (opcional) |
| created_by | UUID | Usuario que creó el cliente |
| created_at | TIMESTAMP | Fecha de creación |
| updated_at | TIMESTAMP | Última actualización |

### Tabla: products

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | UUID | ID único del producto |
| name | TEXT | Nombre del producto |
| description | TEXT | Descripción (opcional) |
| price_one_payment | DECIMAL | Precio pago único |
| price_subscription | DECIMAL | Precio suscripción mensual |
| created_at | TIMESTAMP | Fecha de creación |
| updated_at | TIMESTAMP | Última actualización |

### Tabla: licenses

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | UUID | ID único de la licencia |
| client_id | UUID | ID del cliente |
| product_id | UUID | ID del producto |
| type | TEXT | Tipo: 'licencia_unica' o 'suscripción' |
| start_date | DATE | Fecha de inicio |
| end_date | DATE | Fecha de fin (opcional) |
| status | TEXT | Estado: 'activa', 'inactiva', 'pendiente_pago' |
| created_at | TIMESTAMP | Fecha de creación |
| updated_at | TIMESTAMP | Última actualización |

---

## 🎉 ¡Listo!

Tu base de datos está completamente configurada y lista para usar. Ahora puedes:

1. ✅ Iniciar sesión en tu aplicación
2. ✅ Crear clientes
3. ✅ Agregar productos
4. ✅ Asignar licencias
5. ✅ Gestionar todo desde el dashboard

---

## 📞 Soporte

Si encuentras algún problema:

1. Revisa la sección de [Solución de Problemas](#solución-de-problemas)
2. Verifica los logs en Supabase Dashboard → **Logs**
3. Consulta la [documentación de Supabase](https://supabase.com/docs)

---

**¡Feliz gestión de tu CRM! 🚀**
