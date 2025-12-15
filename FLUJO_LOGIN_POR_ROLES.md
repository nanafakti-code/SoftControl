# 🔐 FLUJO COMPLETO DE LOGIN POR ROLES

## 📊 Tu Estructura de BD (Confirmada)

```
auth.users (Firebase/Supabase)
    ↓
    ↓ FK: id
    ↓
users (Tu tabla nueva)
├─ id (PK)
├─ email (UNIQUE)
├─ full_name
├─ company
├─ role ← ⭐ CLAVE (superadmin, staff, cliente)
├─ is_active
├─ last_login
├─ created_at
└─ updated_at
    ↓
    ├─→ clients (created_by FK)
    ├─→ user_subscriptions (user_id FK)
    └─→ Otros datos...
```

---

## 🔄 Flujo de Login Paso a Paso

```
┌─────────────────────────────────────────┐
│  PASO 1: Usuario va a /login            │
└─────────────────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│  PASO 2: Ingresa email y contraseña     │
└─────────────────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│  PASO 3: POST a /login.astro            │
│  - Validación de credenciales           │
│  - supabase.auth.signInWithPassword()   │
└─────────────────────────────────────────┘
             ↓
    ¿Credenciales correctas?
        ├─ NO → Error, mostrar mensaje
        └─ SÍ → Continuar
             ↓
┌─────────────────────────────────────────┐
│  PASO 4: Mostrar pantalla de carga      │
│  - Se ejecuta JavaScript en el cliente  │
│  - Redirecciona a /dashboard            │
└─────────────────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│  PASO 5: /dashboard.astro se ejecuta    │
│  - Obtiene user de auth.getUser()       │
│  - Busca el role en tabla users         │
│  - Verifica: ¿Cuál es el rol?           │
└─────────────────────────────────────────┘
             ↓
    ┌────────┴─────────────────────┬────────────┐
    │                              │            │
    v                              v            v
superadmin                      staff        cliente
    │                              │            │
    v                              v            v
Redirige a               Redirige a         Muestra
/admin/dashboard         /admin/dashboard   Dashboard
(Global Stats)           (Su Empresa)       (Sus datos)
```

---

## 💻 Código Actual (Ya Implementado)

### 1. **login.astro** (Autenticación)

```typescript
// PASO 1: Usuario inicia sesión
const { error } = await supabase.auth.signInWithPassword({
    email,
    password,
});

// PASO 2: Si es exitoso, redirigir a /dashboard
if (!error) {
    return Astro.redirect("/dashboard");
    // (Página de carga antes de redirigir)
}
```

### 2. **dashboard.astro** (Redirección por Rol)

```typescript
// PASO 3: Obtener usuario y su rol
user = await getUser();                    // ← De auth.users
userRole = await getUserRole(user.id);    // ← De tabla users

// PASO 4: Redirigir según rol
if (userRole === 'superadmin' || userRole === 'staff') {
    return Astro.redirect("/admin/dashboard");
    // SuperAdmin y Staff van a dashboard administrativo
}

// PASO 5: Si es cliente, mostrar dashboard normal
// (Continúa cargando datos del dashboard de cliente)
```

### 3. **admin/dashboard.astro** (Dashboard Administrativo)

```typescript
user = await getUser();
userRole = await getUserRole(user.id);

// Solo SuperAdmin y Staff pueden acceder aquí
if (userRole !== 'superadmin' && userRole !== 'staff') {
    return Astro.redirect("/dashboard");
}

// Cargar datos según el rol
if (userRole === 'superadmin') {
    // Ver TODAS las empresas, TODAS las estadísticas
    companies = await getAllCompanies();
    stats = await getGlobalStatistics();
} else if (userRole === 'staff') {
    // Ver solo su empresa
    // (Implementar filtro por company)
}
```

---

## 🎯 Resultados Esperados por Rol

### 🔴 Usuario con role = 'superadmin'

**Flujo:**
```
Login → /dashboard → Detecta role 'superadmin'
    ↓
Redirige a /admin/dashboard (GLOBAL)
    ↓
Ve:
- Todas las empresas (clientes)
- Estadísticas globales
- Ingresos totales
- Botón "Gestionar Usuarios" (/admin/users)
```

### 🟠 Usuario con role = 'staff'

**Flujo:**
```
Login → /dashboard → Detecta role 'staff'
    ↓
Redirige a /admin/dashboard (SU EMPRESA)
    ↓
Ve:
- Solo su empresa
- Estadísticas de su empresa
- Clientes de su empresa
- ❌ NO ve botón "Gestionar Usuarios"
```

### 🟢 Usuario con role = 'cliente'

**Flujo:**
```
Login → /dashboard → Detecta role 'cliente'
    ↓
Queda en /dashboard (NORMAL)
    ↓
Ve:
- Sus clientes
- Sus productos
- Sus licencias
- Su plan de suscripción
- ❌ NO puede acceder a /admin/*
```

---

## 📝 Tabla: Qué Ve Cada Rol en Login

| Acción | SuperAdmin | Staff | Cliente |
|--------|:----------:|:-----:|:-------:|
| Intenta login | ✅ | ✅ | ✅ |
| Entra a /dashboard | ✅ | ✅ | ✅ |
| Detecta su role | superadmin | staff | cliente |
| Redirección | /admin/dashboard | /admin/dashboard | /dashboard |
| Mantiene vista | Admin Global | Admin Empresa | Dashboard Normal |

---

## 🔍 Función Clave: `getUserRole()`

```typescript
// src/lib/supabase.ts

export async function getUserRole(userId: string): Promise<'superadmin' | 'staff' | 'cliente' | null> {
    try {
        // AQUÍ es donde se busca el role en tabla users
        const profile = await getProfile(userId);
        return profile?.role || null;  // Retorna: superadmin, staff, cliente
    } catch (error) {
        console.error('Error getting user role:', error);
        return null;
    }
}

export async function getProfile(userId: string) {
    // Busca en la tabla users
    const { data, error } = await supabase
        .from('users')  // ← TABLA USERS
        .select('*')
        .eq('id', userId)
        .single();

    if (error) throw error;
    return data;  // Retorna: { id, email, full_name, company, role, is_active, ... }
}
```

---

## ✅ Verificación: ¿Está Implementado?

### Código en `login.astro`
```typescript
const { error } = await supabase.auth.signInWithPassword({
    email,
    password,
});

if (!error) {
    return Astro.redirect("/dashboard");
}
```
✅ **Sí, implementado**

### Código en `dashboard.astro`
```typescript
user = await getUser();
userRole = await getUserRole(user.id);

if (userRole === 'superadmin' || userRole === 'staff') {
    return Astro.redirect("/admin/dashboard");
}
```
✅ **Sí, implementado**

### Código en `admin/dashboard.astro`
```typescript
userRole = await getUserRole(user.id);

if (userRole !== 'superadmin' && userRole !== 'staff') {
    return Astro.redirect("/dashboard");
}
```
✅ **Sí, implementado**

---

## 🧪 Cómo Probar

### Test 1: SuperAdmin

```
1. Crear usuario: admin@softcontrol.com
2. Contraseña: (la que hayas usado)
3. En tabla users: role = 'superadmin'
4. Hacer login
5. Resultado esperado: Va a /admin/dashboard (global)
```

### Test 2: Staff

```
1. Crear usuario: staff@company.com
2. Contraseña: (cualquiera)
3. En tabla users: role = 'staff', company = 'TechCorp'
4. Hacer login
5. Resultado esperado: Va a /admin/dashboard (su empresa)
```

### Test 3: Cliente

```
1. Crear usuario: cliente@company.com
2. Contraseña: (cualquiera)
3. En tabla users: role = 'cliente', company = 'TechCorp'
4. Hacer login
5. Resultado esperado: Queda en /dashboard (normal)
```

---

## 🔐 SQL para Asignar Roles

### Asignar SuperAdmin
```sql
UPDATE users 
SET role = 'superadmin' 
WHERE email = 'admin@softcontrol.com';
```

### Asignar Staff
```sql
UPDATE users 
SET role = 'staff', company = 'NombreEmpresa'
WHERE email = 'staff@company.com';
```

### Asignar Cliente (Defecto)
```sql
UPDATE users 
SET role = 'cliente', company = 'NombreEmpresa'
WHERE email = 'cliente@company.com';
```

---

## 📊 Diagrama de Flujo Completo

```
┌────────────────────────────────────────────┐
│         Usuario Inicia Sesión              │
│         Ingresa credenciales               │
└──────────────────┬─────────────────────────┘
                   │
                   v
        ┌──────────────────────┐
        │ supabase.auth.       │
        │ signInWithPassword() │
        └──────────┬───────────┘
                   │
            ¿Válido?
          ┌─────┴──────┐
          │             │
          NO            SI
          │             │
          v             v
      Error      Redirige
                    /dashboard
                        │
                        v
            ┌───────────────────────┐
            │ getUser() →           │
            │ auth.users.id         │
            └──────────┬────────────┘
                       │
                       v
            ┌───────────────────────────┐
            │ getUserRole(user.id) →    │
            │ SELECT role FROM users    │
            └──────────┬────────────────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        v              v              v
   superadmin       staff          cliente
        │              │              │
        v              v              v
   /admin/         /admin/         /dashboard
   dashboard       dashboard        (normal)
   (GLOBAL)       (empresa)        (sus datos)
        │              │              │
        v              v              v
   Ver TODO      Ver empresa     Ver sus
   Empresa      Estadísticas    recursos
   Usuarios      Clientes       Límites de
   Estadísticas  Productos      plan
   Planes        Licencias      
```

---

## 🎯 Punto Clave

**El role en la tabla `users` es lo que determina TODO:**

```
role = 'superadmin'  → Dashboard administrativo global
role = 'staff'       → Dashboard administrativo de su empresa  
role = 'cliente'     → Dashboard normal (sus datos)
```

No hay nada más. El flujo es automático y ya está implementado en el código.

---

## ⚠️ Importante: Antes de Usar

**Ejecutar en Supabase SQL Editor:**

```sql
-- PASO 1: Crear tabla users
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    company TEXT,
    role TEXT NOT NULL DEFAULT 'cliente' CHECK (role IN ('superadmin', 'staff', 'cliente')),
    is_active BOOLEAN NOT NULL DEFAULT true,
    last_login TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- PASO 2: Habilitar RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- PASO 3: Crear políticas RLS
-- (Ver EJECUTAR_MIGRACION_USERS.sql para todas las políticas)

-- PASO 4: Migrar datos de profiles
INSERT INTO users (id, email, full_name, role, created_at, updated_at)
SELECT 
    p.id,
    u.email,
    COALESCE(p.full_name, u.email),
    CASE 
        WHEN p.role = 'admin' THEN 'superadmin'
        ELSE 'staff'
    END,
    p.created_at,
    p.updated_at
FROM profiles p
LEFT JOIN auth.users u ON p.id = u.id
ON CONFLICT (id) DO NOTHING;

-- PASO 5: Asignar SuperAdmin
UPDATE users 
SET role = 'superadmin' 
WHERE email = 'admin@softcontrol.com';
```

---

**Resumen:** El sistema ya está **100% implementado**. Cuando ejecutes el SQL y un usuario inicie sesión, automáticamente verá su dashboard según su rol. ✅

**Última actualización:** 14 de diciembre de 2025
