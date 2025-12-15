# Sistema de Roles y Permisos - Documentación Técnica

## 📋 Descripción General

Se ha implementado un sistema completo de roles y permisos basado en tres niveles de acceso, similar al desarrollado en la aplicación Flutter. Cada rol tiene permisos específicos y ve diferentes vistas del sistema.

## 🎯 Roles y Permisos

### 1. **SuperAdmin** (admin@softcontrol.com)
**Email especial:** Solo el email `admin@softcontrol.com` puede ser SuperAdmin

**Permisos:**
- ✅ Ver todas las empresas y sus estadísticas
- ✅ Ver estadísticas globales (ventas totales, ingresos, planes)
- ✅ Ver distribución de planes entre empresas
- ✅ Crear, editar y eliminar usuarios
- ✅ Cambiar roles de usuarios
- ✅ Ver detalles de cada empresa cliente
- ✅ Acceso a `/admin/dashboard`
- ✅ Acceso a `/admin/users`
- ✅ Acceso a `/admin/company/[companyId]`

**Dashboard:**
- Panel administrativo con vista global
- Tabla de todas las empresas con sus planes
- Distribución de ingresos por plan
- Botón para gestionar usuarios

---

### 2. **Staff**
**Permisos:**
- ✅ Ver todas las empresas y sus estadísticas
- ✅ Ver estadísticas globales (ventas totales, ingresos, planes)
- ✅ Ver distribución de planes entre empresas
- ✅ Ver detalles de cada empresa cliente
- ❌ **NO** puede crear, editar o eliminar usuarios
- ❌ **NO** puede cambiar roles de usuarios

**Dashboard:**
- Mismo dashboard que SuperAdmin (`/admin/dashboard`)
- **Sin acceso a `/admin/users`**
- Acceso a `/admin/company/[companyId]`
- Panel administrativo con vista global

---

### 3. **Client** (Empresa Cliente)
**Permisos:**
- ✅ Ver solo sus propios datos
- ✅ Ver estadísticas de su empresa (clientes, productos, licencias)
- ✅ Gestionar sus clientes
- ✅ Gestionar sus productos
- ✅ Gestionar sus licencias
- ✅ Ver su plan actual y actualizar
- ❌ **NO** puede ver datos de otras empresas
- ❌ **NO** puede ver panel administrativo
- ❌ **NO** puede gestionar usuarios

**Dashboard:**
- Dashboard de empresa (`/dashboard`)
- Acceso a `/clients`, `/products`, `/licenses`, `/pricing`
- Límites según el plan de suscripción

---

## 📁 Archivos Creados/Modificados

### Nuevas Páginas

1. **`src/pages/admin/dashboard.astro`**
   - Dashboard administrativo para SuperAdmin y Staff
   - Muestra todas las empresas, estadísticas globales, ingresos
   - Tabla filtrada de empresas con sus planes
   - Acceso a detalles de empresa

2. **`src/pages/admin/users.astro`**
   - Gestión de usuarios (solo para SuperAdmin)
   - Tabla de todos los usuarios
   - Selector de rol y botón actualizar
   - Formulario POST para cambiar roles

3. **`src/pages/admin/company/[companyId].astro`**
   - Página de detalle de empresa
   - Información completa: email, plan, estado
   - Estadísticas: clientes, productos, licencias
   - Información de suscripción e ingresos

### Funciones Nuevas en `src/lib/supabase.ts`

```typescript
// Determinación de rol
export async function getUserRole(userId: string): Promise<'superadmin' | 'staff' | 'client' | null>
export async function isSuperAdmin(userId: string): Promise<boolean>

// Estadísticas globales
export async function getCompanySalesData(companyId?: string)
export async function getAllCompanies()
export async function getGlobalStatistics()
```

### Componentes Modificados

**`src/components/Navbar.astro`**
- Ahora detecta el rol del usuario
- Muestra diferentes menús según el rol:
  - **SuperAdmin/Staff:** Links a `/admin/dashboard` y `/admin/users`
  - **Client:** Links a `/dashboard`, `/clients`, `/products`, etc.

**`src/pages/dashboard.astro`**
- Redirige a `/admin/dashboard` si el usuario es SuperAdmin o Staff
- Dashboard genérico para clientes normales

---

## 🔐 Sistema de Control de Acceso

### Validación en Servidor

Cada página realiza validaciones:

```astro
---
const user = await getUser();
const userRole = await getUserRole(user.id);

// Solo SuperAdmin y Staff pueden acceder
if (userRole !== 'superadmin' && userRole !== 'staff') {
    return Astro.redirect("/dashboard");
}

// Solo SuperAdmin puede acceder
if (userRole !== 'superadmin') {
    return Astro.redirect("/admin/dashboard");
}
---
```

### Validación en Cliente

El navbar muestra/oculta opciones según el rol:

```astro
{userRole === 'superadmin' || userRole === 'staff' ? (
    // Mostrar opciones de admin
) : (
    // Mostrar opciones de cliente
)}
```

---

## 📊 Datos Mostrados por Rol

### SuperAdmin/Staff Dashboard

```
┌─────────────────────────────────────────────────────────────┐
│                    Dashboard Administrativo                  │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Total Empresas  |  Total Clientes  |  Total Productos  │  │
│        15        |        342       |        127        │  │
│                                                              │
│  ─────────────────────────────────────────────────────────  │
│                                                              │
│            Distribución de Planes                           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Gratuito: 5  │  │ Básico: 7    │  │ Prof.: 3    │      │
│  │ €0/mes       │  │ €69.93/mes   │  │ €89.97/mes  │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│                                                              │
│  ─────────────────────────────────────────────────────────  │
│                                                              │
│  Empresa           │ Plan       │ Precio │ Estado │ Desde   │
│  ─────────────────────────────────────────────────────────  │
│  TechCorp          │ Profesional│ €29.99 │ Activo │ 15/12   │
│  StartupXYZ        │ Básico     │ €9.99  │ Activo │ 10/12   │
│  SmallBusiness     │ Gratuito   │ €0.00  │ Activo │ 05/12   │
│  ...               │ ...        │ ...    │ ...    │ ...     │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Client Dashboard

```
┌─────────────────────────────────────────────────────────────┐
│                      Dashboard                              │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│      ┌────────────────────────────────────────────┐         │
│      │         Plan Básico - €9.99/mes            │         │
│      │      [Cambiar Plan]  [Gestionar]          │         │
│      └────────────────────────────────────────────┘         │
│                                                              │
│  Mis Clientes: 8/10  |  Mis Productos: 3/5  |  Licencias: │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Flujo de Autenticación

### 1. Login
```
Usuario entra → Se autentica con email/contraseña
              → Sistema busca en profiles.role
              → Redirecciona según rol
```

### 2. Después del Login
```
SuperAdmin/Staff     →  /admin/dashboard
Client              →  /dashboard
```

### 3. Acceso a Rutas
```
GET /admin/dashboard
    ├─ Solo SuperAdmin/Staff
    ├─ Redirecciona a /dashboard si no
    └─ Carga datos globales

GET /admin/users
    ├─ Solo SuperAdmin
    ├─ Redirecciona a /admin/dashboard si Staff
    └─ Redirecciona a /dashboard si Client

GET /dashboard
    ├─ Redirecciona a /admin/dashboard si SuperAdmin/Staff
    └─ Muestra dashboard de cliente normal
```

---

## 📱 Navegación por Rol

### SuperAdmin/Staff

**Desktop:**
- Logo → /admin/dashboard
- Admin (icono) → /admin/dashboard
- Usuarios (solo SuperAdmin) → /admin/users

**Mobile:**
- Same as desktop but in hamburger menu

### Client

**Desktop:**
- Logo → /dashboard
- Dashboard → /dashboard
- Clientes → /clients
- Productos → /products
- Licencias → /licenses
- Planes → /pricing

**Mobile:**
- Same as desktop but in hamburger menu

---

## 🛡️ Seguridad

### Validación Double-Layer

1. **Servidor (Astro):** Valida rol antes de renderizar
2. **Cliente (Navbar):** Muestra/oculta links basado en rol

### Protección de Datos

- Las funciones de Supabase usan RLS (Row Level Security)
- Users solo ven datos propios (excepto SuperAdmin/Staff)
- Redirecciones automáticas si se intenta acceder sin permiso

### Email Especial

- `admin@softcontrol.com` = SuperAdmin automáticamente
- Verificación en `isSuperAdmin()`

---

## 📊 Estadísticas Disponibles

### Para SuperAdmin/Staff

```typescript
getGlobalStatistics() → {
    totalClients: number,      // Clientes de todas las empresas
    totalProducts: number,     // Productos de todas las empresas
    activeLicenses: number,    // Licencias activas globales
    activeSubscriptions: number // Suscripciones activas
}

getAllCompanies() → Company[]  // Todas las empresas
getCompanySalesData() → Sale[] // Datos de ventas de todas
```

### Para Client

```typescript
getStatistics() → {
    totalClients: number,      // Sus clientes
    totalProducts: number,     // Sus productos
    activeLicenses: number     // Sus licencias activas
}

getUserSubscription(userId) → Subscription
getSubscriptionLimits(userId) → Limits
```

---

## 🔧 Configuración Requerida

### En Supabase

El campo `profiles.role` debe contener:
- `'superadmin'` - Solo para admin@softcontrol.com
- `'staff'` - Para usuarios con acceso administrativo
- `'client'` - Para empresas clientes normales

### En Variables de Entorno

No se requieren variables especiales, todo se basa en:
- `profiles.role` en la base de datos
- `profiles.email` para identificar SuperAdmin

---

## 🚀 Próximas Mejoras

1. **Filtros Avanzados:** Filtrar empresas por plan, estado, fecha
2. **Exportación:** Exportar datos de empresas y estadísticas
3. **Búsqueda:** Buscar empresas por nombre o email
4. **Gráficas:** Visualizar ingresos, crecimiento, etc.
5. **Logs:** Registrar acciones de SuperAdmin y Staff
6. **Audit:** Historial de cambios realizados

---

## 📝 Cambios en la Base de Datos

**No se requieren cambios en la estructura**. El sistema usa:
- Tabla `profiles` (campo `role` existente)
- Tabla `user_subscriptions` (existente)
- Tabla `subscription_plans` (existente)

El campo `role` ya debe contener los valores:
- `'superadmin'`
- `'staff'`
- `'client'` (o NULL, que se trata como client)

---

## ✅ Testing Recomendado

1. **Login como SuperAdmin (admin@softcontrol.com)**
   - ✅ Accede a /admin/dashboard
   - ✅ Ve todas las empresas
   - ✅ Puede acceder a /admin/users
   - ✅ Puede cambiar roles de usuarios

2. **Login como Staff**
   - ✅ Accede a /admin/dashboard
   - ✅ Ve todas las empresas
   - ❌ NO puede acceder a /admin/users
   - ❌ NO ve botón de "Gestionar Usuarios"

3. **Login como Client**
   - ✅ Accede a /dashboard
   - ✅ Ve solo sus datos
   - ❌ NO accede a /admin/dashboard
   - ❌ NO ve opciones de admin en navbar

