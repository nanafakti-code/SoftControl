# 🔐 Sistema de Roles - Guía Visual y de Implementación

## 📋 Estructura de Roles

```
┌─────────────────────────────────────────────────────────┐
│                    TABLA: users                         │
├─────────────────────────────────────────────────────────┤
│  id (UUID)                                              │
│  email (TEXT)                                           │
│  full_name (TEXT)                                       │
│  company (TEXT)                                         │
│  role (TEXT) ← Punto crucial para permisos              │
│  is_active (BOOLEAN)                                    │
│  last_login (TIMESTAMP)                                 │
│  created_at (TIMESTAMP)                                 │
│  updated_at (TIMESTAMP)                                 │
└─────────────────────────────────────────────────────────┘

        ┌─────────┬──────────┬────────────┐
        │          │          │            │
        v          v          v            v
    superadmin   staff     cliente      (otros)
```

---

## 🎯 Roles Disponibles

### 1. **SUPERADMIN** 👑
- **Email especial:** `admin@softcontrol.com`
- **Descripción:** Administrador supremo con acceso total
- **Dashboards:** `/admin/dashboard`, `/admin/users`
- **Datos visibles:** TODOS
- **Acciones permitidas:**
  - ✅ Ver todas las empresas
  - ✅ Ver estadísticas globales
  - ✅ Gestionar roles de usuarios
  - ✅ Ver ingresos totales
  - ✅ Modificar planes
  - ✅ Acceder a `/admin/users`

### 2. **STAFF** 📊
- **Descripción:** Administrador de su empresa
- **Dashboards:** `/admin/dashboard` (solo su empresa)
- **Datos visibles:** De su propia empresa
- **Acciones permitidas:**
  - ✅ Ver clientes de su empresa
  - ✅ Ver estadísticas de su empresa
  - ✅ Ver productos de su empresa
  - ✅ Ver licencias de su empresa
  - ❌ Ver otras empresas
  - ❌ Cambiar roles
  - ❌ Modificar planes
  - ❌ Acceder a `/admin/users` (redirige a `/admin/dashboard`)

### 3. **CLIENTE** 👤
- **Descripción:** Usuario final que usa la aplicación
- **Dashboards:** `/dashboard` (dashboard normal)
- **Datos visibles:** Solo sus propios datos
- **Acciones permitidas:**
  - ✅ Crear clientes
  - ✅ Editar clientes propios
  - ✅ Eliminar clientes propios
  - ✅ Crear productos
  - ✅ Editar productos propios
  - ✅ Crear licencias
  - ❌ Ver datos de otras empresas
  - ❌ Acceder a `/admin/*`
  - ⚠️ Respetar límites de su plan

---

## 🔄 Flujo de Autenticación y Dashboard

```
┌──────────────────────┐
│  Usuario Inicia      │
│     Sesión           │
└──────────┬───────────┘
           │
           v
┌──────────────────────────────────────────┐
│  Se obtiene user_id de auth.users        │
└──────────┬───────────────────────────────┘
           │
           v
┌──────────────────────────────────────────┐
│  SELECT role FROM users WHERE id = ?     │
│                                          │
│  ¿Existe el usuario en tabla users?      │
└──────────┬───────────────────────────────┘
           │
      ┌────┴─────────────────────────────┐
      │                                  │
      v                                  v
   SÍ (role encontrado)            NO (usuario nuevo)
      │                                  │
      v                                  v
 ┌─────────────────┐        ┌──────────────────────┐
 │ Cargar rol:     │        │ Crear en tabla users │
 │ • superadmin    │        │ role = 'cliente'     │
 │ • staff         │        │ (por defecto)        │
 │ • cliente       │        └──────────────────────┘
 └────────┬────────┘
          │
          v
┌─────────────────────────────────────────────┐
│         ¿Cuál es el rol?                    │
└────────┬────────────┬────────────┬──────────┘
         │            │            │
         v            v            v
    superadmin      staff       cliente
         │            │            │
         v            v            v
┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│  Redirect    │ │  Redirect    │ │  Redirect    │
│ /admin/      │ │ /admin/      │ │ /dashboard   │
│ dashboard    │ │ dashboard    │ │              │
│ (Global)     │ │ (Su empresa) │ │ (Sus datos)  │
└──────────────┘ └──────────────┘ └──────────────┘
         │            │            │
         v            v            v
    ┌─────────────────────────────────┐
    │  Renderizar Dashboard Específico│
    │  + RLS en todas las queries     │
    └─────────────────────────────────┘
```

---

## 🔍 Ejemplo: Usuario Intenta Acceder a `/admin/users`

```
Usuario con role = 'staff' intenta acceder a /admin/users
    ↓
Código en admin/users.astro verifica:
    if (!isSuperAdminUser) {
        return Astro.redirect("/admin/dashboard");
    }
    ↓
SÍ es superadmin → Entra a /admin/users
NO es superadmin → Redirige a /admin/dashboard
```

---

## 💾 Ejemplo: Query de Clientes con RLS

### Tabla: clients

```sql
CREATE POLICY "Users can view own clients"
    ON clients
    FOR SELECT
    USING (
        created_by = auth.uid()  -- Usuario propietario
        OR EXISTS (
            SELECT 1 FROM users
            WHERE users.id = auth.uid()
            AND users.role IN ('superadmin', 'staff')  -- Admins ven todo
        )
    );
```

**Comportamiento:**
- **Cliente intenta:** `SELECT * FROM clients`
  - ✅ VE: Sus propios clientes
  - ❌ NO VE: Clientes de otros
  
- **Staff intenta:** `SELECT * FROM clients`
  - ✅ VE: Todos los clientes (su empresa)
  
- **SuperAdmin intenta:** `SELECT * FROM clients`
  - ✅ VE: Todos los clientes (todas las empresas)

---

## 📊 Tabla Comparativa de Accesos

| Acción | SuperAdmin | Staff | Cliente |
|--------|:----------:|:-----:|:-------:|
| Ver todas empresas | ✅ | ❌ | ❌ |
| Ver su empresa | ✅ | ✅ | ✅ |
| Ver clientes globales | ✅ | ✅ | ❌ |
| Ver sus clientes | ✅ | ✅ | ✅ |
| Crear clientes | ✅ | ✅ | ✅ |
| Editar clientes ajenos | ✅ | ✅ | ❌ |
| Eliminar clientes | ✅ | ✅ | ❌ |
| Ver /admin/dashboard | ✅ | ✅ | ❌ |
| Ver /admin/users | ✅ | ❌ | ❌ |
| Cambiar roles | ✅ | ❌ | ❌ |
| Modificar planes | ✅ | ❌ | ❌ |
| Generar reportes | ✅ | ✅ | ❌ |

---

## 🚀 Implementación Paso a Paso

### Fase 1: Crear tabla users en BD
```sql
-- Ver: EJECUTAR_MIGRACION_USERS.sql
-- PASO 1: Crear tabla users
```

### Fase 2: Migrar datos
```sql
-- PASO 2: Migrar de profiles a users
```

### Fase 3: Actualizar código TypeScript
```typescript
// Ya hecho en src/lib/supabase.ts
// Cambios realizados:
// - getProfile() → busca en users
// - getAllCompanies() → rol = 'cliente'
// - Nuevas políticas RLS en todas las tablas
```

### Fase 4: Actualizar páginas Astro
```typescript
// Ya hecho en:
// - src/pages/admin/users.astro
// - src/components/Navbar.astro
// - src/pages/dashboard.astro
```

### Fase 5: Asignar SuperAdmin
```sql
UPDATE users 
SET role = 'superadmin' 
WHERE email = 'admin@softcontrol.com';
```

---

## 🧪 Testing

### Test 1: SuperAdmin Access
```
Email: admin@softcontrol.com
Pasos:
1. ✅ Iniciar sesión
2. ✅ Debe aparecer botón "Dashboard Administrativo"
3. ✅ Acceder a /admin/dashboard
4. ✅ Ver todas las empresas
5. ✅ Ver botón "Gestionar Usuarios"
6. ✅ Acceder a /admin/users
7. ✅ Ver lista de usuarios
8. ✅ Poder cambiar roles
```

### Test 2: Staff Access
```
Email: staff@company.com (con role='staff')
Pasos:
1. ✅ Iniciar sesión
2. ✅ Debe aparecer botón "Dashboard Administrativo"
3. ✅ Acceder a /admin/dashboard
4. ✅ Ver solo empresas de su company
5. ✅ Intentar acceder a /admin/users
6. ✅ Redirige a /admin/dashboard
```

### Test 3: Cliente Access
```
Email: cliente@company.com (con role='cliente')
Pasos:
1. ✅ Iniciar sesión
2. ✅ NO debe aparecer "Dashboard Administrativo"
3. ✅ Ver /dashboard normal
4. ✅ Ver solo sus clientes
5. ✅ Intentar acceder a /admin/*
6. ✅ Redirige a /dashboard
```

---

## 🔒 Seguridad

### Doble Capa de Seguridad

```
┌─────────────────────────────────────────┐
│  CAPA 1: Backend (Supabase RLS)        │
│  - Las queries respetan el role        │
│  - La BD filtra automáticamente        │
│  - Imposible burlar desde cliente      │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│  CAPA 2: Frontend (Astro/React)        │
│  - No muestra UI a usuarios no autorizados
│  - Redirige a dashboard apropiado      │
│  - Mejor UX                            │
└─────────────────────────────────────────┘
```

### Principio de Menor Privilegio
- Por defecto: rol = 'cliente'
- SuperAdmin debe asignarse explícitamente
- Staff debe asignarse explícitamente
- RLS filtra en todos los niveles

---

## 📝 Notas Importantes

1. **Email SuperAdmin:**
   - Hardcodeado: `admin@softcontrol.com`
   - También se verifica `role = 'superadmin'`
   - Actualizable vía UI en `/admin/users`

2. **Campos requeridos:**
   - `email`: Único y requerido
   - `full_name`: Requerido
   - `role`: Debe ser superadmin, staff o cliente

3. **Comportamiento por defecto:**
   - Nuevos usuarios = `role = 'cliente'`
   - Nuevos usuarios = `is_active = true`
   - Nuevos usuarios = `company = NULL` (si no especificado)

4. **RLS Apply:**
   - Automáticamente en SELECT, INSERT, UPDATE, DELETE
   - No hay excepciones para superadmin en BD
   - Política específica permite a superadmin todo

---

## 🆘 Troubleshooting

### "No tengo acceso a /admin/dashboard"
```
1. Verificar role en tabla users:
   SELECT role FROM users WHERE id = current_user_id;
2. Verificar que role es 'superadmin' o 'staff'
3. Si no, actualizar:
   UPDATE users SET role = 'superadmin' WHERE email = 'admin@softcontrol.com';
```

### "No puedo cambiar el rol de un usuario"
```
1. Verificar que TÚ eres superadmin
2. Verificar que la tabla users existe
3. Verificar permisos en Supabase > Auth > Policies
```

### "Los usuarios ven datos que no deberían"
```
1. Verificar que RLS está habilitado:
   SELECT schemaname, tablename, rowsecurity 
   FROM pg_tables WHERE tablename = 'users';
2. Verificar políticas están activas:
   SELECT * FROM pg_policies WHERE tablename = 'users';
```

---

**Última actualización:** 14 de diciembre de 2025  
**Versión:** 2.0 (Con tabla users)  
**Estado:** ✅ Implementado
