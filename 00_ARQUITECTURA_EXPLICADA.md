# 🏗️ ARQUITECTURA DE BASE DE DATOS - EXPLICACIÓN DETALLADA

## 📋 Resumen Ejecutivo

Este documento explica la **arquitectura limpia, escalable y segura** de tu base de datos reconstruida desde cero.

---

## 🔄 FLUJO DE CREACIÓN

```
┌─────────────────────────────────────────────────────────────┐
│ 1. RESET TOTAL                                              │
│    └─ DROP TABLE IF EXISTS (elimina en orden inverso)       │
│    └─ DROP TYPE (elimina ENUMs)                             │
├─────────────────────────────────────────────────────────────┤
│ 2. CREAR ENUMS                                              │
│    └─ user_role (superadmin | staff | empresa)              │
│    └─ license_status (active | inactive | expired...)       │
│    └─ subscription_status (active | cancelled | expired...)  │
├─────────────────────────────────────────────────────────────┤
│ 3. CREAR FUNCIONES                                          │
│    └─ is_superadmin() - verifica role                       │
│    └─ is_staff() - verifica role                            │
├─────────────────────────────────────────────────────────────┤
│ 4. CREAR TABLAS (orden: dependencias primero)               │
│    └─ users                                                 │
│    └─ subscription_plans                                    │
│    └─ users_subscriptions (FK a users y plans)              │
│    └─ products (FK a users)                                 │
│    └─ licenses (FK a users y products)                      │
│    └─ clients_empresa (FK a users)                          │
├─────────────────────────────────────────────────────────────┤
│ 5. HABILITAR RLS                                            │
│    └─ ALTER TABLE ... ENABLE ROW LEVEL SECURITY             │
├─────────────────────────────────────────────────────────────┤
│ 6. CREAR POLÍTICAS RLS                                      │
│    └─ Por tabla y por rol (SUPERADMIN / STAFF / EMPRESA)    │
├─────────────────────────────────────────────────────────────┤
│ 7. INSERTAR DATOS (planes de suscripción)                   │
│    └─ Free, Basic, Pro, Enterprise                          │
└─────────────────────────────────────────────────────────────┘
```

---

## 📊 ESTRUCTURA DE TABLAS

### 1️⃣ **USERS** (usuarios del sistema)

```
├─ id (UUID, PK) → auth.users.id de Supabase
├─ email (VARCHAR, UNIQUE) → Identificador único
├─ full_name (VARCHAR)
├─ role (ENUM: superadmin, staff, empresa)
├─ is_active (BOOLEAN, DEFAULT true)
├─ last_login (TIMESTAMP)
├─ created_at (TIMESTAMP, DEFAULT NOW())
└─ updated_at (TIMESTAMP, DEFAULT NOW())

ÍNDICES:
  - email
  - role
  - created_at DESC

RESTRICCIONES:
  - email debe ser válido (regex check)
```

**Relaciones:**
- ← users_subscriptions (1 usuario, muchas suscripciones)
- ← products (1 usuario crea muchos products)
- ← licenses (1 usuario emite muchas licenses)
- ← clients_empresa (1 empresa tiene muchos clientes)

---

### 2️⃣ **SUBSCRIPTION_PLANS** (planes disponibles)

```
├─ id (UUID, PK)
├─ name (VARCHAR, UNIQUE) → Free, Basic, Pro, Enterprise
├─ description (TEXT)
├─ price_monthly (DECIMAL) → 0.00, 29.99, 99.99, etc
├─ max_products (INT) → límite de productos
├─ max_clients (INT) → límite de clientes
├─ features (JSONB) → características en JSON
├─ created_at (TIMESTAMP, DEFAULT NOW())
└─ updated_at (TIMESTAMP, DEFAULT NOW())

ÍNDICES:
  - name

RESTRICCIONES:
  - price_monthly >= 0
  - max_products > 0 AND max_clients > 0
```

**Datos por defecto:**

| Plan | Precio/mes | Productos | Clientes | Features |
|------|-----------|-----------|----------|----------|
| 🟦 Free | $0 | 5 | 10 | Community support, sin API |
| 🟩 Basic | $29.99 | 50 | 100 | Email support, API, sin analytics |
| 🟪 Pro | $99.99 | 500 | 1000 | Priority support, API, analytics, custom domain |
| 🔴 Enterprise | Custom | ∞ | ∞ | 24/7 support, SSO, account manager |

**Relaciones:**
- → users_subscriptions (1 plan, muchas suscripciones)

---

### 3️⃣ **USERS_SUBSCRIPTIONS** (suscripción activa por usuario)

```
├─ id (UUID, PK)
├─ user_id (UUID, FK → users.id) ON DELETE CASCADE
├─ plan_id (UUID, FK → subscription_plans.id) ON DELETE RESTRICT
├─ status (ENUM: active, cancelled, expired, paused)
├─ started_at (TIMESTAMP, DEFAULT NOW())
├─ ends_at (TIMESTAMP, NULL si indefinida)
├─ created_at (TIMESTAMP, DEFAULT NOW())
└─ updated_at (TIMESTAMP, DEFAULT NOW())

ÍNDICES:
  - user_id
  - status

RESTRICCIONES:
  - UNIQUE (user_id) WHERE status = 'active' → solo 1 suscripción activa
```

**Lógica:**
- Un usuario solo puede tener **1 suscripción ACTIVA**
- Puede tener múltiples históricas (status = cancelled/expired)

**Relaciones:**
- → users (muchos a 1)
- → subscription_plans (muchos a 1)

---

### 4️⃣ **PRODUCTS** (productos que crea cada empresa)

```
├─ id (UUID, PK)
├─ user_id (UUID, FK → users.id) ON DELETE CASCADE
├─ name (VARCHAR, NOT NULL)
├─ description (TEXT)
├─ price (DECIMAL, DEFAULT 0)
├─ sku (VARCHAR, UNIQUE) → código único del producto
├─ is_active (BOOLEAN, DEFAULT true)
├─ created_at (TIMESTAMP, DEFAULT NOW())
└─ updated_at (TIMESTAMP, DEFAULT NOW())

ÍNDICES:
  - user_id
  - created_at DESC
  - is_active

RESTRICCIONES:
  - price >= 0
```

**Relaciones:**
- → users (muchos a 1)
- ← licenses (1 product, muchas licenses)

---

### 5️⃣ **LICENSES** (licencias de productos)

```
├─ id (UUID, PK)
├─ user_id (UUID, FK → users.id) ON DELETE CASCADE
├─ product_id (UUID, FK → products.id) ON DELETE CASCADE
├─ license_key (VARCHAR, UNIQUE) → la clave de licencia real
├─ status (ENUM: active, inactive, expired, suspended)
├─ customer_email (VARCHAR)
├─ customer_name (VARCHAR)
├─ expires_at (TIMESTAMP)
├─ created_at (TIMESTAMP, DEFAULT NOW())
└─ updated_at (TIMESTAMP, DEFAULT NOW())

ÍNDICES:
  - user_id
  - product_id
  - status
  - expires_at
  - license_key

RESTRICCIONES:
  - expires_at NULL o > created_at
```

**Relaciones:**
- → users (muchos a 1)
- → products (muchos a 1)

---

### 6️⃣ **CLIENTS_EMPRESA** (clientes de cada empresa)

```
├─ id (UUID, PK)
├─ empresa_id (UUID, FK → users.id) ON DELETE CASCADE
├─ name (VARCHAR, NOT NULL)
├─ email (VARCHAR, NOT NULL) → debe ser válido
├─ phone (VARCHAR)
├─ company (VARCHAR)
├─ notes (TEXT)
├─ is_active (BOOLEAN, DEFAULT true)
├─ created_at (TIMESTAMP, DEFAULT NOW())
└─ updated_at (TIMESTAMP, DEFAULT NOW())

ÍNDICES:
  - empresa_id
  - email
  - created_at DESC

RESTRICCIONES:
  - email debe ser válido (regex check)
  - UNIQUE (empresa_id, email) → no duplicados por empresa
```

**Relaciones:**
- → users (muchos a 1, empresa_id es FK a users.id)

---

## 🔐 ROW LEVEL SECURITY (RLS)

### ¿Cómo funciona RLS?

RLS actúa como un **cortafuegos en la base de datos**. Cada query se filtra automáticamente según:
- ✅ `auth.uid()` - El usuario autenticado actual
- ✅ Su `role` en la tabla users
- ✅ Las políticas configuradas

**Sin RLS:** El usuario vería TODOS los datos
**Con RLS:** El usuario solo ve lo que las políticas permiten

---

### 🟣 SUPERADMIN - Permisos Totales

```
┌─────────────────────────────────────────┐
│ SUPERADMIN → Acceso Total a Todo        │
├─────────────────────────────────────────┤
│ ✅ Ver TODAS las tablas                 │
│ ✅ Crear en TODAS las tablas            │
│ ✅ Modificar TODOS los registros        │
│ ✅ Eliminar TODOS los registros         │
│ ✅ Gestionar usuarios (roles)           │
│ ✅ Crear/editar planes                  │
│ ✅ Ver todas las suscripciones          │
└─────────────────────────────────────────┘
```

**Políticas:**
```sql
-- En cada tabla:
CREATE POLICY "table_superadmin" ON table_name
  FOR ALL
  USING (is_superadmin());  -- función helper
```

---

### 🔵 STAFF - Soporte y Gestión

```
┌──────────────────────────────────────────┐
│ STAFF → Crear y Ver (Sin Eliminación)    │
├──────────────────────────────────────────┤
│ ✅ Ver TODOS los products                │
│ ✅ Crear products                        │
│ ✅ Ver TODAS las licenses                │
│ ✅ Crear licenses                        │
│ ✅ Ver TODOS los clients                 │
│ ✅ Crear clients                         │
│ ✅ Ver todas las suscripciones (soporte) │
│                                          │
│ ❌ NO puede crear usuarios               │
│ ❌ NO puede modificar roles              │
│ ❌ NO puede eliminar nada                │
│ ❌ NO puede ver tablas de config         │
└──────────────────────────────────────────┘
```

**Políticas:**
```sql
-- Lectura total (no restricción de user_id):
CREATE POLICY "table_staff_read" ON table_name
  FOR SELECT
  USING (is_staff());

-- Creación total (no verificar owner):
CREATE POLICY "table_staff_insert" ON table_name
  FOR INSERT
  WITH CHECK (is_staff());
```

---

### 🟢 EMPRESA - Datos Propios

```
┌──────────────────────────────────────────────┐
│ EMPRESA → Solo SUS Datos                     │
├──────────────────────────────────────────────┤
│ ✅ Ver SUS products (user_id = auth.uid())   │
│ ✅ Crear products                            │
│ ✅ Modificar SUS products                    │
│ ✅ Eliminar SUS products                     │
│                                              │
│ ✅ Ver SUS licenses                          │
│ ✅ Crear licenses                            │
│ ✅ Modificar SUS licenses                    │
│ ✅ Eliminar SUS licenses                     │
│                                              │
│ ✅ Ver SUS clients                           │
│ ✅ Crear clients                             │
│ ✅ Modificar SUS clients                     │
│ ✅ Eliminar SUS clients                      │
│                                              │
│ ✅ Ver SU suscripción                        │
│                                              │
│ ❌ Ver datos de otras empresas               │
│ ❌ Modificar registros de otros              │
│ ❌ Ver usuarios del sistema                  │
└──────────────────────────────────────────────┘
```

**Políticas:**
```sql
-- Lectura propia:
CREATE POLICY "table_empresa_read" ON table_name
  FOR SELECT
  USING (user_id = auth.uid());  -- solo sus datos

-- Crear (asegura user_id = auth.uid()):
CREATE POLICY "table_empresa_insert" ON table_name
  FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Modificar (solo sus datos):
CREATE POLICY "table_empresa_update" ON table_name
  FOR UPDATE
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Eliminar (solo sus datos):
CREATE POLICY "table_empresa_delete" ON table_name
  FOR DELETE
  USING (user_id = auth.uid());
```

---

## 📊 Matriz de Permisos Completa

```
                 SUPERADMIN  STAFF   EMPRESA
──────────────────────────────────────────────
users
  SELECT           ✅        ❌      Solo SÍ MISMO
  INSERT           ✅        ❌      ❌
  UPDATE           ✅        ❌      Solo SÍ MISMO
  DELETE           ✅        ❌      ❌
──────────────────────────────────────────────
plans
  SELECT           ✅        ✅      ✅
  INSERT           ✅        ❌      ❌
  UPDATE           ✅        ❌      ❌
  DELETE           ✅        ❌      ❌
──────────────────────────────────────────────
users_subscriptions
  SELECT           ✅        ✅      Solo la SUYA
  INSERT           ✅        ❌      ❌
  UPDATE           ✅        ❌      Solo la SUYA
  DELETE           ✅        ❌      ❌
──────────────────────────────────────────────
products
  SELECT           ✅        ✅      Solo los SUYOS
  INSERT           ✅        ✅      Solo los SUYOS
  UPDATE           ✅        ✅      Solo los SUYOS
  DELETE           ✅        ❌      Solo los SUYOS
──────────────────────────────────────────────
licenses
  SELECT           ✅        ✅      Solo los SUYOS
  INSERT           ✅        ✅      Solo los SUYOS
  UPDATE           ✅        ✅      Solo los SUYOS
  DELETE           ✅        ❌      Solo los SUYOS
──────────────────────────────────────────────
clients_empresa
  SELECT           ✅        ✅      Solo los SUYOS
  INSERT           ✅        ✅      Solo los SUYOS
  UPDATE           ✅        ✅      Solo los SUYOS
  DELETE           ✅        ❌      Solo los SUYOS
```

---

## 🔍 Ejemplos de RLS en Acción

### Ejemplo 1: Usuario EMPRESA query products

```typescript
// Desde código frontend (empresa user_id = "abc123")
const { data } = await supabase
  .from('products')
  .select('*');

// RLS AUTOMÁTICAMENTE filtra:
// SELECT * FROM products WHERE user_id = 'abc123'

// ✅ Resultado: Solo ve SUS products
// ❌ No ve products de otras empresas
```

### Ejemplo 2: STAFF query licenses

```typescript
// Staff intenta listar todas las licencias
const { data } = await supabase
  .from('licenses')
  .select('*');

// RLS AUTOMÁTICAMENTE permite (is_staff() = true):
// SELECT * FROM licenses

// ✅ Resultado: Ve TODAS las licenses
// Útil para soporte técnico
```

### Ejemplo 3: EMPRESA intenta modificar clients de otro

```typescript
// Empresa A (user_id = "abc123") intenta:
const { error } = await supabase
  .from('clients_empresa')
  .update({ name: 'Nuevo nombre' })
  .eq('id', 'xyz789')
  .eq('empresa_id', 'diferente_id');  // ID de empresa B

// RLS lo BLOQUEA porque:
// UPDATE clients_empresa 
// WHERE id = 'xyz789' AND empresa_id = 'abc123'  (su id)
// 
// El registro tiene empresa_id = 'diferente_id'
// ❌ WHERE condition no se cumple → Error 403 Forbidden
```

---

## 🔐 Mecanismos de Seguridad

### 1. FUNCIONES HELPER
```typescript
is_superadmin()  // SELECT EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'superadmin')
is_staff()       // SELECT EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'staff')
```

**Ventajas:**
- ✅ No hardcodear roles
- ✅ Reutilizable
- ✅ SECURITY DEFINER: ejecuta con permisos BD

### 2. POLÍTICAS SEPARADAS POR ACCIÓN
```sql
CREATE POLICY "... SELECT ..."  -- Lectura
CREATE POLICY "... INSERT ..."  -- Crear
CREATE POLICY "... UPDATE ..."  -- Modificar
CREATE POLICY "... DELETE ..."  -- Eliminar
```

**Ventajas:**
- ✅ Granular control
- ✅ Permite crear sin permitir modificar
- ✅ Más seguro

### 3. CONSTRAINTS (Restricciones de DB)
```sql
-- Ejemplo: Solo 1 suscripción activa por usuario
CONSTRAINT unique_active_subscription UNIQUE (user_id) 
WHERE status = 'active'::subscription_status
```

**Ventajas:**
- ✅ Integridad de datos garantizada
- ✅ Imposible bypasear desde código
- ✅ Validación a nivel base datos

### 4. TRIGGERS (Futuros, opcionales)
```sql
-- Ejemplo (no incluido en script, pero posible):
CREATE TRIGGER update_timestamp BEFORE UPDATE ON users
  FOR EACH ROW SET NEW.updated_at = NOW();
```

---

## 🔗 Diagrama de Relaciones

```
                    ┌─────────────────┐
                    │     users       │
                    │  (roles: 3)     │
                    └────────┬────────┘
                             │
                    ┌────────┴────────┐
                    │                 │
          ┌─────────▼────────┐ ┌─────────▼──────────┐
          │ products         │ │ clients_empresa    │
          │ (user_id FK)     │ │ (empresa_id FK)    │
          └─────────┬────────┘ └────────────────────┘
                    │
          ┌─────────▼──────────┐
          │ licenses           │
          │ (user_id + product │
          │  _id FKs)          │
          └───────────────────┘

    ┌──────────────────────────────┐
    │  subscription_plans          │
    │  (planes: Free, Basic, Pro)  │
    └──────────────┬───────────────┘
                   │
    ┌──────────────▼──────────────┐
    │  users_subscriptions        │
    │  (plan_id + user_id FKs)    │
    │  (unique: 1 activa/usuario) │
    └─────────────────────────────┘
```

---

## ⚙️ Configuración de Stripe (Futura)

Este diseño está preparado para integración con Stripe sin cambios:

```typescript
// Ejemplo de flujo futuro:
1. Usuario elige plan en /pricing
2. Se crea Payment Intent en Stripe
3. Stripe → webhook → actualiza users_subscriptions.status
4. RLS automáticamente limita acceso según nuevo plan
5. Frontend lee max_products de subscription_plans
```

**Sin necesidad de migración** 👍

---

## ✅ Checklist de Instalación

- [ ] Ejecutar script SQL en Supabase SQL Editor (copiar y pegar TODO)
- [ ] Sin errores de sintaxis
- [ ] Ver planes en `SELECT * FROM subscription_plans;`
- [ ] Crear usuario superadmin en Supabase Auth
- [ ] Insertar en tabla users con role='superadmin'
- [ ] Probar login
- [ ] Verificar RLS ejecutando:

```sql
-- Como usuario empresa
SELECT * FROM products;  -- Solo VE los SUYOS
SELECT * FROM clients_empresa;  -- Solo VE los SUYOS

-- Como staff
SELECT * FROM products;  -- Ve TODOS
SELECT * FROM clients_empresa;  -- Ve TODOS

-- Como superadmin
SELECT * FROM users;  -- Ve TODO + puede modificar roles
```

---

## 📞 Troubleshooting

### "ERROR: null value in column id..."
→ El usuario no existe en `auth.users` aún

### "ERROR: permission denied..."
→ RLS está bloqueando. Verificar roles y policies.

### "No me redirige a /admin/dashboard"
→ `getUserRole()` retorna `null`. Verificar tabla users.role

---

**Script completo listo para Supabase: `00_BD_RESET_COMPLETO_DESDE_CERO.sql`**

**Última actualización:** 14 de diciembre de 2025  
**Estado:** ✅ Producción-ready
