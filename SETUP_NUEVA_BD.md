# 🚀 Setup Nueva Base de Datos - PASO A PASO

## Tabla de Contenidos
1. [Ejecutar Script SQL en Supabase](#paso-1-ejecutar-script-sql)
2. [Crear Trigger Automático](#paso-2-crear-trigger)
3. [Crear Usuario Admin](#paso-3-crear-usuario-admin)
4. [Verificar Todo Funciona](#paso-4-verificacion)

---

## PASO 1: Ejecutar Script SQL en Supabase

### ⚙️ Acción:
1. Ve a tu **Supabase Dashboard**
2. Selecciona tu proyecto **SoftControl**
3. Ve a **SQL Editor** (la pestaña de SQL)
4. **Copia TODO el contenido** de: `00_BD_RESET_COMPLETO_DESDE_CERO.sql`
5. **Pega** en el SQL Editor
6. Haz click en **Execute** (botón verde)
7. Espera a que termine (debe decir "All done")

### ✅ Debería crear:
- ✅ 2 tipos ENUM (license_status, subscription_status)
- ✅ 6 tablas: profiles, subscription_plans, user_subscriptions, products, licenses, clients
- ✅ Índices para performance
- ✅ RLS habilitado
- ✅ Políticas de seguridad
- ✅ 4 planes de suscripción

---

## PASO 2: Crear Trigger Automático para Profiles

Cuando alguien se registra en Supabase Auth, debe crearse automáticamente su profile.

### Copiar y ejecutar en SQL Editor:

```sql
-- Crear función que inserta profile automáticamente
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, email, full_name, role, is_active)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email),
    'user',
    true
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Crear trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();
```

### ✅ Resultado esperado:
- Cada nuevo usuario en auth.users tendrá automáticamente un registro en profiles

---

## PASO 3: Crear Usuario Admin

### 3.1 Crear en Supabase Auth:
1. Ve a **Authentication** → **Users**
2. Click en **Add user**
3. Completa:
   - Email: `admin@softcontrol.com`
   - Password: (elige uno seguro)
   - Auto confirm: ✅ activado
4. Click **Save**
5. **Copia el UUID** (ID del usuario) que aparece

### 3.2 Actualizar el profile a admin:
Ejecuta en SQL Editor (reemplaza YOUR_UUID):

```sql
-- Reemplaza YOUR_UUID con el ID del usuario que copiaste
UPDATE profiles 
SET role = 'superadmin', full_name = 'Administrador'
WHERE id = 'YOUR_UUID';
```

---

## PASO 4: Verificación

### 4.1 Ver qué se creó:

Ejecuta estas queries en SQL Editor para verificar:

```sql
-- Ver todas las tablas
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- Ver planes de suscripción
SELECT id, name, price_monthly, max_products, max_clients FROM subscription_plans;

-- Ver usuarios/profiles
SELECT id, email, full_name, role, is_active FROM profiles;

-- Ver políticas RLS
SELECT tablename, policyname FROM pg_policies 
WHERE schemaname = 'public'
ORDER BY tablename, policyname;
```

### 4.2 Verificar RLS está activo:

```sql
SELECT tablename, rowsecurity FROM pg_tables 
WHERE schemaname = 'public' AND tablename IN 
('profiles', 'subscription_plans', 'user_subscriptions', 'products', 'licenses', 'clients');
```

---

## 🎯 Próximos Pasos en Tu App

### 1️⃣ **El código TypeScript YA ESTÁ ACTUALIZADO**
   - ✅ `src/lib/supabase.ts` actualizado
   - ✅ Todas las referencias a `users` cambiadas a `profiles`
   - ✅ Funciones de clientes, productos, licenses adaptadas

### 2️⃣ **Probar Login**
   - Login con: `admin@softcontrol.com` y tu contraseña
   - Deberías acceder sin problemas

### 3️⃣ **Crear Cliente/Producto/Licencia**
   - Ya funcionan con la nueva BD
   - Automáticamente se asocian a tu usuario (user_id)

### 4️⃣ **Verificar RLS (Seguridad)**
   - Usuario A NO puede ver datos de Usuario B
   - Cada usuario solo ve sus propios: clients, products, licenses

---

## 📊 Estructura de Tablas

```
profiles (usuarios)
├── id (UUID, vinculado a auth.users)
├── email
├── full_name
├── role
├── is_active
└── timestamps

subscription_plans
├── id
├── name (Free, Basic, Pro, Enterprise)
├── price_monthly
├── max_products
├── max_clients
└── features (JSONB)

user_subscriptions (suscripción activa por usuario)
├── id
├── user_id → profiles
├── plan_id → subscription_plans
├── status (active, cancelled, expired, paused)
└── timestamps

products
├── id
├── user_id → profiles
├── name
├── price
├── sku
└── timestamps

licenses
├── id
├── user_id → profiles (quien emite)
├── product_id → products
├── license_key (única)
├── customer_email
├── status (active, inactive, expired, suspended)
└── timestamps

clients
├── id
├── user_id → profiles (dueño)
├── name
├── email
├── phone
├── company
└── timestamps
```

---

## 🔒 Políticas RLS (Seguridad)

Cada tabla tiene políticas que aseguran:

| Tabla | Política |
|-------|----------|
| **profiles** | Users ven su profile, superadmin ve todos |
| **subscription_plans** | Todos leen planes activos |
| **user_subscriptions** | Cada usuario solo su suscripción |
| **products** | Todos leen, cada user CRUD sus products |
| **licenses** | Todos leen, cada user CRUD sus licenses |
| **clients** | Todos leen, cada user CRUD sus clients |

---

## ❌ Si Algo Falla

### Error: "Table does not exist"
- ✅ Ejecutaste el script SQL completo?
- ✅ Sin errores en la ejecución?

### Error: "Permission denied"
- Probablemente RLS bloqueado
- Verifica que el usuario tenga el role correcto

### Error: "Trigger not found"
- ✅ Ejecutaste el script del PASO 2?

---

## 📞 Soporte Rápido

Si necesitas reiniciar todo:

```sql
-- CUIDADO: Esto elimina TODO
DROP TABLE IF EXISTS licenses CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS user_subscriptions CASCADE;
DROP TABLE IF EXISTS subscription_plans CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS profiles CASCADE;
DROP TYPE IF EXISTS license_status CASCADE;
DROP TYPE IF EXISTS subscription_status CASCADE;
DROP FUNCTION IF EXISTS handle_new_user() CASCADE;
```

Luego vuelve al PASO 1.

---

**¡Listo! Tu BD nueva está lista para funcionar con la app.** 🎉
