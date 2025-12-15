# 🏗️ ARQUITECTURA COMPLETA - TABLA USERS CON ROLES

## 📐 Diagrama General del Sistema

```
┌─────────────────────────────────────────────────────────────────┐
│                    AUTENTICACIÓN (Supabase Auth)               │
│                           ↓                                     │
│                    auth.users (Firebase)                       │
│              (email, password, id, etc.)                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         │ FOREIGN KEY
                         ↓
┌─────────────────────────────────────────────────────────────────┐
│                      TABLA: users                               │
├─────────────────────────────────────────────────────────────────┤
│  id (UUID) ────────────→ PK + FK a auth.users(id)              │
│  email (TEXT UNIQUE)──→ Identificador alternativo              │
│  full_name (TEXT)────→ Nombre completo del usuario             │
│  company (TEXT)──────→ Empresa/Organización                    │
│  role (TEXT)─────────→ ⭐ CLAVE: superadmin | staff | cliente   │
│  is_active (BOOLEAN)─→ Control de acceso                       │
│  last_login (TS)─────→ Auditoría de acceso                     │
│  created_at (TS)─────→ Timestamp de creación                   │
│  updated_at (TS)─────→ Timestamp de actualización              │
├─────────────────────────────────────────────────────────────────┤
│ RLS HABILITADO: ✅ Todas las operaciones filtradas por role    │
│ 5 Políticas: SuperAdmin | Staff Company | Own Profile | etc.   │
└────────────────┬────────────┬────────────┬─────────────────────┘
                 │            │            │
     ┌───────────┘            │            └──────────────┐
     │                        │                           │
     v                        v                           v
┌──────────────┐    ┌──────────────────┐    ┌──────────────────┐
│  clients     │    │  user_subscr.    │    │  products        │
│              │    │                  │    │                  │
│ created_by   │────│  user_id ────────┼────│                  │
│   (FK)       │    │    (FK)          │    │                  │
└──────────────┘    └──────────────────┘    └──────────────────┘
     ↓                      ↓
┌──────────────┐    ┌──────────────────┐
│  licenses    │    │  subscription_   │
│              │    │     plans        │
│              │    │                  │
│ product_id   │    │  Planes:         │
│ client_id    │    │  - Gratuito      │
│              │    │  - Básico        │
│              │    │  - Profesional   │
│              │    │  - Enterprise    │
└──────────────┘    └──────────────────┘
```

---

## 🔐 Flujo de Autenticación y Autorización

```
┌──────────────────┐
│  Usuario intenta │
│  iniciar sesión  │
└────────┬─────────┘
         │
         v
┌──────────────────────────────────────────┐
│  Supabase Auth valida credenciales       │
│  auth.users(id, email, password_hash)    │
└────────┬─────────────────────────────────┘
         │
         v
┌──────────────────────────────────────────┐
│  Se obtiene user_id de auth.users        │
└────────┬─────────────────────────────────┘
         │
         v
┌──────────────────────────────────────────┐
│  SELECT role FROM users WHERE id = ?     │
│                                          │
│  RLS: ¿Usuario autenticado? → Ver propio │
└────────┬─────────────────────────────────┘
         │
         v
┌──────────────────────────────────────────┐
│        ¿Cuál es el role?                 │
├─────────────────┬──────────────┬─────────┤
│                 │              │         │
v                 v              v         v
superadmin      staff         cliente   (none)
    │             │              │         │
    v             v              v         v
FULL ACCESS  COMPANY ACCESS  OWN DATA   DENY
```

---

## 🎭 Tres Vistas Diferentes por Rol

### 📐 SUPERADMIN Dashboard (`/admin/dashboard`)

```
┌─────────────────────────────────────────────────────┐
│          Dashboard Administrativo Global             │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ Estadísticas Globales                       │   │
│  ├─────────────────────────────────────────────┤   │
│  │ • Total Clientes: 1.234                     │   │
│  │ • Total Productos: 567                      │   │
│  │ • Licencias Activas: 2.345                  │   │
│  │ • Suscripciones Activas: 345                │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ Distribución de Planes                      │   │
│  ├─────────────────────────────────────────────┤   │
│  │ Gratuito: 89 clientes    €0/mes             │   │
│  │ Básico:   156 clientes   €1.558/mes         │   │
│  │ Prof:     78 clientes    €2.339/mes         │   │
│  │ Enterprise: 22 clientes  €2.198/mes         │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ Empresas Clientes (Tabla)                   │   │
│  ├─────────────────────────────────────────────┤   │
│  │ Empresa      │ Email      │ Plan│ Precio   │   │
│  ├──────────────┼────────────┼─────┼─────────┤   │
│  │ TechCorp     │ tech@...   │Prof │€29.99   │   │
│  │ DesignHub    │ design@... │Bas  │€9.99    │   │
│  │ StartupXYZ   │ startup@.. │Grat │€0.00    │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│  [Gestionar Usuarios]                              │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 📊 STAFF Dashboard (`/admin/dashboard` - Su Empresa)

```
┌─────────────────────────────────────────────────────┐
│  Dashboard - Mi Empresa (TechCorp)                  │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ Estadísticas de TechCorp                    │   │
│  ├─────────────────────────────────────────────┤   │
│  │ • Clientes: 45                              │   │
│  │ • Productos: 12                             │   │
│  │ • Licencias Activas: 78                     │   │
│  │ • Suscripción: Plan Profesional (€29.99)    │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ Clientes de TechCorp (Tabla)                │   │
│  ├─────────────────────────────────────────────┤   │
│  │ Nombre         │ Email      │ Teléfono    │   │
│  ├────────────────┼────────────┼─────────────┤   │
│  │ Cliente A      │ a@...      │ 123-456     │   │
│  │ Cliente B      │ b@...      │ 789-012     │   │
│  │ (más...)       │            │             │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│ ❌ NO ver: Gestionar Usuarios                      │
│ ❌ NO ver: Otras empresas                          │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### 👤 CLIENTE Dashboard (`/dashboard`)

```
┌─────────────────────────────────────────────────────┐
│  Dashboard - Mi Empresa                             │
├─────────────────────────────────────────────────────┤
│                                                     │
│  [Clientes] [Productos] [Licencias] [Pricing]      │
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ Mis Clientes                                │   │
│  ├─────────────────────────────────────────────┤   │
│  │                                             │   │
│  │ [Crear Cliente]                             │   │
│  │                                             │   │
│  │ • Cliente 1    [Editar] [Eliminar]         │   │
│  │ • Cliente 2    [Editar] [Eliminar]         │   │
│  │ • Cliente 3    [Editar] [Eliminar]         │   │
│  │                                             │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│  ⚠️ Límites de Plan (Gratuito):                    │
│  ├─ Clientes: 4/5  ██████████████░░░░░░░░░░░░    │
│  ├─ Productos: 1/2 █████████░░░░░░░░░░░░░░░░░░  │
│  └─ Licencias: 2/5 ████░░░░░░░░░░░░░░░░░░░░░░   │
│                                                     │
│ ❌ NO ver: Otras empresas                          │
│ ❌ NO ver: Admin dashboards                        │
│                                                     │
└─────────────────────────────────────────────────────┘
```

---

## 🔒 Políticas RLS en Acción

### Ejemplo 1: Query `SELECT * FROM clients`

```
┌────────────────────────────────────────────────────┐
│  User intenta: SELECT * FROM clients               │
└────────┬─────────────────────────────────────────────┘
         │
         v
┌────────────────────────────────────────────────────┐
│  Supabase valida RLS:                              │
│  ¿Quién eres?                                      │
└────────┬─────────────────┬──────────────┬──────────┘
         │                 │              │
         v                 v              v
    superadmin          staff          cliente
    (admin)          (staff@co)      (user@co)
         │                 │              │
         v                 v              v
    Ver TODOS        Ver su empresa   Ver solo suyos
   (2 mil clientes) (45 clientes)    (2 clientes)
         │                 │              │
         └────────┬────────┘──────┬───────┘
                  │               │
                  v               v
           ┌──────────────┐  ┌──────────────┐
           │ BD devuelve: │  │ BD devuelve: │
           │ 2000 rows    │  │ 45 rows      │ 2 rows
           └──────────────┘  └──────────────┘
```

### Ejemplo 2: Intento de Hack

```
┌────────────────────────────────────────────────────┐
│  Cliente intenta (HACK):                           │
│  UPDATE clients SET price = 0 WHERE id != my_id    │
└────────┬─────────────────────────────────────────────┘
         │
         v
┌────────────────────────────────────────────────────┐
│  Supabase valida RLS UPDATE Policy:                │
│  ¿Puedes modificar clientes de otros?              │
│                                                    │
│  Policy: created_by = auth.uid()                   │
│          OR role IN ('superadmin', 'staff')        │
└────────┬─────────────────────────────────────────────┘
         │
    ¿CUMPLE? NO
         │
         v
┌────────────────────────────────────────────────────┐
│  ERROR: Policy violation                           │
│  0 rows updated                                    │
│                                                    │
│  ✅ SEGURIDAD GARANTIZADA (imposible burlar)       │
└────────────────────────────────────────────────────┘
```

---

## 📊 Tablas Relacionadas

```
┌──────────────────────────────────────────────────────────────┐
│                   TABLA: users                               │
│  (PK: id, Role: superadmin/staff/cliente)                    │
└──────────┬───────────────────────────────────────────────────┘
           │ FK: created_by
           ├────────────────────────────────────┐
           │                                    │
           v                                    v
    ┌──────────────────┐              ┌──────────────────┐
    │    clients       │              │    products      │
    │                  │              │                  │
    │ id (PK)          │              │ id (PK)          │
    │ name             │              │ name             │
    │ email            │              │ price_one_payment│
    │ created_by (FK)  │              │ price_subscript. │
    │ created_at       │              │ created_at       │
    │ updated_at       │              │ updated_at       │
    └────────┬─────────┘              └──────────────────┘
             │ FK: client_id
             │
             v
    ┌──────────────────┐
    │    licenses      │
    │                  │
    │ id (PK)          │
    │ client_id (FK)   │
    │ product_id (FK)  │
    │ type             │
    │ start_date       │
    │ end_date         │
    │ status           │
    │ created_at       │
    │ updated_at       │
    └──────────────────┘

    ┌──────────────────────────────────────────┐
    │   user_subscriptions                     │
    │                                          │
    │ id (PK)                                  │
    │ user_id (FK) ──→ FK a users.id          │
    │ plan_id (FK) ──→ FK a subscription_plans│
    │ status (active/cancelled/expired)       │
    │ started_at, expires_at, cancelled_at    │
    │ created_at, updated_at                  │
    └──────────────────────────────────────────┘

    ┌──────────────────────────────────────────┐
    │   subscription_plans                     │
    │                                          │
    │ id (PK)                                  │
    │ name (gratuito, basico, prof, ent)      │
    │ display_name                             │
    │ price_monthly                            │
    │ max_clients, max_products, max_licenses │
    │ is_active                                │
    │ created_at, updated_at                   │
    └──────────────────────────────────────────┘
```

---

## 🔄 Flujo de Roles y Permisos

```
┌─────────────────────────────────┐
│   Usuario inicia sesión         │
└────────────┬────────────────────┘
             │
             v
┌─────────────────────────────────────────────────────┐
│  getDashboard() en Astro:                           │
│  1. Obtener user_id                                │
│  2. SELECT role FROM users WHERE id = user_id      │
└────────────┬────────────────────────────────────────┘
             │
             v
┌─────────────────────────────────────────────────────┐
│       ¿Cuál es el role?                            │
└───┬─────────────────┬──────────────────┬───────────┘
    │                 │                  │
    v                 v                  v
┌─────────────┐  ┌──────────────┐  ┌──────────────┐
│ superadmin  │  │    staff     │  │   cliente    │
├─────────────┤  ├──────────────┤  ├──────────────┤
│ getUser()   │  │ getUser()    │  │ getUser()    │
│ → admin env │  │ → staff env  │  │ → client env │
│             │  │              │  │              │
│ Render:     │  │ Render:      │  │ Render:      │
│ • /admin/   │  │ • /admin/    │  │ • /dashboard │
│   dashboard │  │   dashboard  │  │              │
│ • /admin/   │  │ • (no users) │  │              │
│   users     │  │              │  │              │
│             │  │              │  │              │
│ Queries:    │  │ Queries:     │  │ Queries:     │
│ • Ver TODO  │  │ • Su empresa │  │ • Sus datos  │
│ • RLS FULL  │  │ • RLS COMPANY│  │ • RLS OWN    │
└─────────────┘  └──────────────┘  └──────────────┘
     │                 │                  │
     v                 v                  v
  Dashboard A      Dashboard B        Dashboard C
```

---

## 🎯 Matriz de Control de Acceso (RLS)

### Tabla: users

| Acción | Super | Staff | Client |
|--------|:-----:|:-----:|:------:|
| Ver todos | ✅ | ❌ | ❌ |
| Ver su empresa | ✅ | ✅ | ❌ |
| Ver propio perfil | ✅ | ✅ | ✅ |
| Actualizar propio | ✅ | ✅ | ✅ |
| Actualizar otros | ✅ | ❌ | ❌ |

### Tabla: clients

| Acción | Super | Staff | Client |
|--------|:-----:|:-----:|:------:|
| Ver todos | ✅ | ✅ | ❌ |
| Ver suyos | ✅ | ✅ | ✅ |
| Crear | ✅ | ✅ | ✅ |
| Editar ajenos | ✅ | ✅ | ❌ |
| Eliminar | ✅ | ✅ | ❌ |

### Tabla: user_subscriptions

| Acción | Super | Staff | Client |
|--------|:-----:|:-----:|:------:|
| Ver todas | ✅ | ✅ | ❌ |
| Ver suya | ✅ | ✅ | ✅ |
| Crear | ✅ | ✅ | ✅ |
| Actualizar ajena | ✅ | ❌ | ❌ |

### Tabla: subscription_plans

| Acción | Super | Staff | Client |
|--------|:-----:|:-----:|:------:|
| Ver planes | ✅ | ✅ | ✅ |
| Modificar | ✅ | ❌ | ❌ |

---

## 📝 Notas de Implementación

1. **Tabla users es la base**
   - Centro de gravedad del sistema de permisos
   - Todas las otras tablas referencia a users

2. **RLS es automático**
   - No necesitas código especial
   - Supabase lo valida en cada query
   - Imposible burlar desde cliente

3. **Roles son strings simples**
   - Fácil de cambiar vía SQL
   - Fácil de cambiar vía UI
   - Cambios aplican inmediatamente

4. **Dashboards son condicionales**
   - Frontend elige qué renderizar
   - Backend (RLS) valida cada query
   - Doble seguridad

5. **Auditoría incluida**
   - last_login registra acceso
   - updated_at registra cambios
   - created_at registra cuándo se creó

---

**Arquitectura Final Version:** 2.0  
**Última actualización:** 14 de diciembre de 2025  
**Estado:** ✅ Completo y Funcional
