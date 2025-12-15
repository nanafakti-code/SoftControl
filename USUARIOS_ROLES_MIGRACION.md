<!-- ACTUALIZACIÓN DE BD - TABLA USERS CON ROLES -->

# 🔄 Migración a Tabla `users` con Roles

## 📋 Resumen de Cambios

Se ha refactorizado completamente la estructura de usuarios para usar una tabla `users` centralizada con soporte para tres roles:

- **superadmin**: Acceso total (admin@softcontrol.com)
- **staff**: Acceso administrativo limitado a su empresa
- **cliente**: Acceso restringido a su propia empresa

---

## 📊 Nuevas Estructuras de BD

### Tabla `users`

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    company TEXT,
    role TEXT NOT NULL DEFAULT 'cliente' 
         CHECK (role IN ('superadmin', 'staff', 'cliente')),
    is_active BOOLEAN NOT NULL DEFAULT true,
    last_login TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### Cambios en Referencias

| Tabla | Cambio | Antes | Después |
|-------|--------|-------|---------|
| `user_subscriptions` | FK | `profiles(id)` | `users(id)` |
| `clients` | FK | `profiles(id)` | `users(id)` |
| Políticas RLS | Tabla | `profiles` | `users` |

---

## 🔐 Políticas RLS (Row Level Security)

### Tabla `users`

#### SuperAdmin
- ✅ Ver todos los usuarios
- ✅ Actualizar cualquier usuario
- ✅ Gestionar roles

#### Staff
- ✅ Ver usuarios de su empresa
- ✅ Ver su propio perfil
- ❌ Modificar usuarios

#### Cliente
- ✅ Ver su propio perfil
- ❌ Ver otros usuarios

---

## 🚀 Pasos para Migrar

### Paso 1: Ejecutar Script de Refactorización

```sql
-- Ejecutar: users_refactor_migration.sql
-- Este script:
-- 1. Crea la tabla users
-- 2. Migra datos de profiles a users
-- 3. Actualiza las referencias en otras tablas
-- 4. Configura las políticas RLS
```

### Paso 2: Verificar Datos

```sql
-- Ver todos los usuarios con sus roles
SELECT id, email, full_name, company, role, is_active 
FROM users 
ORDER BY created_at DESC;

-- Ver distribución de roles
SELECT role, COUNT(*) as cantidad
FROM users
GROUP BY role;
```

### Paso 3: Asignar SuperAdmin

```sql
-- OPCIÓN 1: En Supabase SQL Editor
UPDATE users 
SET role = 'superadmin' 
WHERE email = 'admin@softcontrol.com';

-- OPCIÓN 2: A través de la aplicación
-- Ir a /admin/users y cambiar el rol desde la UI
```

---

## 📁 Archivos Actualizados

### Backend (Supabase)
- ✅ **users_refactor_migration.sql**: Script principal de migración
- ✅ **subscription_migration.sql**: Actualizado para usar `users`

### TypeScript
- ✅ **src/lib/supabase.ts**:
  - `getProfile()` → busca en `users`
  - `getClients()` → referencia a `users`
  - `getClientById()` → referencia a `users`
  - `getCompanySalesData()` → referencia a `users`
  - `getAllCompanies()` → busca rol `'cliente'`

### Páginas Astro
- ✅ **src/pages/admin/users.astro**: 
  - Todas las queries usan `users`
  - Actualización de roles desde `users`

---

## 🎯 Roles y Permisos

### SuperAdmin (admin@softcontrol.com)

**Acceso a Dashboards:**
- ✅ `/admin/dashboard` - estadísticas globales
- ✅ `/admin/users` - gestión de usuarios
- ✅ `/admin/company/[id]` - detalles de empresa

**Capacidades:**
- 👁️ Ver todas las empresas
- 📊 Ver estadísticas globales
- 👥 Gestionar roles de usuarios
- 💰 Ver ingresos totales
- ⚙️ Modificar planes de suscripción

### Staff

**Acceso a Dashboards:**
- ✅ `/admin/dashboard` - solo su empresa
- ❌ `/admin/users` (redirects a `/admin/dashboard`)
- ✅ `/admin/company/[id]` - solo su empresa

**Capacidades:**
- 👁️ Ver todos los clientes
- 📊 Ver estadísticas de su empresa
- ❌ No puede cambiar roles
- ❌ No puede ver otras empresas
- ❌ No puede modificar planes

### Cliente

**Acceso a Dashboards:**
- ✅ `/dashboard` - dashboard normal
- ❌ `/admin/*` (redirects a `/dashboard`)

**Capacidades:**
- 👁️ Ver solo sus clientes
- 📝 Crear/editar/eliminar sus clientes
- 📦 Gestionar sus productos
- 🔖 Gestionar sus licencias
- ✅ Respetar límites de plan

---

## 🔄 Flujo de Autenticación

```
Usuario Inicia Sesión
    ↓
Se obtiene su ID de auth.users
    ↓
Se busca en tabla users
    ↓
Se obtiene su rol (superadmin, staff, cliente)
    ↓
Dashboard condicional:
    - superadmin → /admin/dashboard (global)
    - staff → /admin/dashboard (su empresa)
    - cliente → /dashboard (sus datos)
```

---

## ✅ Verificación Post-Migración

### 1. Verificar tabla creada
```sql
SELECT * FROM users LIMIT 5;
```

### 2. Verificar roles asignados
```sql
SELECT role, COUNT(*) FROM users GROUP BY role;
```

### 3. Verificar referencias
```sql
-- user_subscriptions
SELECT COUNT(*) FROM user_subscriptions WHERE user_id IS NULL;

-- clients
SELECT COUNT(*) FROM clients WHERE created_by IS NULL;
```

### 4. Pruebas de acceso
- [ ] SuperAdmin puede acceder a /admin/dashboard
- [ ] SuperAdmin puede acceder a /admin/users
- [ ] Staff puede acceder a /admin/dashboard
- [ ] Staff NO puede acceder a /admin/users
- [ ] Cliente ve su dashboard normal
- [ ] Cliente NO puede acceder a /admin/*

---

## 📝 Cambios en Queries

### Antes (Usando profiles)
```typescript
const { data } = await supabase
    .from('profiles')
    .select('id, full_name, email, role')
    .eq('role', 'client');
```

### Después (Usando users)
```typescript
const { data } = await supabase
    .from('users')
    .select('id, full_name, email, role')
    .eq('role', 'cliente');
```

**Nota:** El rol 'client' cambió a 'cliente' para consistencia con idioma.

---

## 🆘 Troubleshooting

### Error: "Tabla users no existe"
→ Ejecutar `users_refactor_migration.sql` en Supabase SQL Editor

### Error: "No hay permisos para actualizar usuarios"
→ Verificar que el usuario tiene rol `superadmin`

### Error: "Violación de constraint"
→ Verificar que `email` es único
→ Verificar que `role` está en ['superadmin', 'staff', 'cliente']

---

## 📚 Documentación Relacionada

- SISTEMA_ROLES_PERMISOS.md - Descripción completa del sistema
- GUIA_ROLES_RAPIDA.md - Guía rápida de implementación
- users_refactor_migration.sql - Script SQL de migración

---

**Última actualización:** 14 de diciembre de 2025
**Estado:** ✅ Implementado y verificado
