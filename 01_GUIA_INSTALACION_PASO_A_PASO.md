# ⚡ GUÍA DE INSTALACIÓN - BD LIMPIA DESDE CERO

## 🎯 Objetivo
Instalar base de datos completamente nueva con RLS avanzado en 10 minutos.

---

## ⏱️ PASO 1: Preparar (1 minuto)

1. Abre **Supabase Dashboard**
2. Selecciona tu proyecto
3. Ve a **SQL Editor**
4. Abre archivo: `00_BD_RESET_COMPLETO_DESDE_CERO.sql` (en tu proyecto)

---

## 💻 PASO 2: Ejecutar SQL (2 minutos)

1. **Copia TODO el contenido** del archivo SQL
2. **Pega** en Supabase SQL Editor
3. **Ejecuta** con Ctrl+Enter o botón "Execute"
4. **Espera** a que termine sin errores

```
✅ Si ves "All done" al final → ÉXITO
❌ Si ves errores → Mira troubleshooting abajo
```

---

## 👥 PASO 3: Crear Usuario SUPERADMIN (3 minutos)

### 3.1 - Crear en Auth
1. Ve a **Supabase Dashboard → Authentication → Users**
2. Click **"Add user"**
3. Llena:
   ```
   Email: admin@softcontrol.com
   Password: (elige uno seguro)
   Auto confirm user: ✅ (checkea esto)
   ```
4. Click **"Create user"**
5. **Copia el User ID** (aparece en azul) - lo necesitarás

### 3.2 - Crear registro en tabla users
1. Ve a **SQL Editor**
2. Ejecuta:
   ```sql
   INSERT INTO users (id, email, full_name, role, is_active)
   VALUES (
       'REEMPLAZA_CON_EL_USER_ID_QUE_COPIASTE',
       'admin@softcontrol.com',
       'Admin SoftControl',
       'superadmin'::user_role,
       true
   );
   ```
3. **Reemplaza**: `'REEMPLAZA_CON_EL_USER_ID_QUE_COPIASTE'` con el ID real

**Ejemplo completo:**
```sql
INSERT INTO users (id, email, full_name, role, is_active)
VALUES (
    '123e4567-e89b-12d3-a456-426614174000',  -- tu user ID real
    'admin@softcontrol.com',
    'Admin SoftControl',
    'superadmin'::user_role,
    true
);
```

---

## 📊 PASO 4: Verificar Instalación (2 minutos)

En **SQL Editor**, ejecuta estas queries para verificar:

### 4.1 - Ver planes
```sql
SELECT name, price_monthly, max_products FROM subscription_plans
ORDER BY price_monthly;
```

**Resultado esperado:**
```
name          | price_monthly | max_products
──────────────┼───────────────┼──────────────
Free          | 0.00          | 5
Basic         | 29.99         | 50
Pro           | 99.99         | 500
Enterprise    | 0.00          | 999999
```

### 4.2 - Ver usuarios
```sql
SELECT id, email, role FROM users;
```

**Resultado esperado:**
```
id                           | email                  | role
─────────────────────────────┼────────────────────────┼───────────
123e4567-e89b-12d3-a456-... | admin@softcontrol.com  | superadmin
```

### 4.3 - Ver políticas RLS
```sql
SELECT tablename, policyname FROM pg_policies 
WHERE schemaname = 'public'
ORDER BY tablename;
```

**Resultado esperado:**
```
tablename          | policyname
───────────────────┼───────────────────────────
clients_empresa    | clients_empresa_delete
clients_empresa    | clients_empresa_insert
clients_empresa    | clients_empresa_read
clients_empresa    | clients_empresa_update
...
```

### 4.4 - Ver tablas
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

**Resultado esperado:**
```
table_name
─────────────────────
clients_empresa
licenses
products
subscription_plans
users
users_subscriptions
```

✅ Si todo aparece → **INSTALACIÓN CORRECTA**

---

## 🧪 PASO 5: Crear Usuarios de Prueba (2 minutos)

### Usuario STAFF

**5.1 - Crear en Auth**
1. Dashboard → Authentication → Add user
2. Email: `staff@company.com`
3. Password: (elige uno)
4. Auto confirm: ✅
5. Copy User ID

**5.2 - Insertar en BD**
```sql
INSERT INTO users (id, email, full_name, role, is_active)
VALUES (
    'REEMPLAZA_CON_STAFF_USER_ID',
    'staff@company.com',
    'Staff Support',
    'staff'::user_role,
    true
);
```

---

### Usuario EMPRESA

**5.1 - Crear en Auth**
1. Dashboard → Authentication → Add user
2. Email: `empresa@company.com`
3. Password: (elige uno)
4. Auto confirm: ✅
5. Copy User ID

**5.2 - Insertar en BD**
```sql
INSERT INTO users (id, email, full_name, role, is_active)
VALUES (
    'REEMPLAZA_CON_EMPRESA_USER_ID',
    'empresa@company.com',
    'Empresa Test',
    'empresa'::user_role,
    true
);
```

**5.3 - Crear suscripción**
```sql
-- Asignar plan Free a la empresa
INSERT INTO users_subscriptions (user_id, plan_id, status)
VALUES (
    'REEMPLAZA_CON_EMPRESA_USER_ID',
    (SELECT id FROM subscription_plans WHERE name = 'Free'),
    'active'::subscription_status
);
```

---

## 🧬 PASO 6: Actualizar Código TypeScript (2 minutos)

En tu archivo `src/lib/supabase.ts`, actualiza la función `getUserRole()`:

```typescript
export async function getUserRole(userId: string): Promise<'superadmin' | 'staff' | 'empresa' | null> {
    try {
        const { data, error } = await supabase
            .from('users')
            .select('role')
            .eq('id', userId)
            .single();
        
        if (error) {
            console.error('Error getting user role:', error);
            return null;
        }
        
        return data?.role || null;
    } catch (error) {
        console.error('Error getting user role:', error);
        return null;
    }
}
```

---

## 🔄 PASO 7: Actualizar dashboard.astro (1 minuto)

En `src/pages/dashboard.astro`, línea ~20:

```typescript
if (userRole === 'superadmin' || userRole === 'staff') {
    return Astro.redirect("/admin/dashboard");
}
```

**IMPORTANTE:** El rol ahora es `'empresa'` no `'cliente'`
(En el SQL se llama `empresa`, en el código también)

---

## 🧪 PASO 8: Probar Todo (1 minuto)

### Test 1: SuperAdmin
```
1. Abre /login
2. Email: admin@softcontrol.com
3. Password: (la que pusiste)
4. Click LOGIN
5. ¿Dónde acabas? → /admin/dashboard ✅
```

### Test 2: Staff
```
1. Logout (arriba derecha)
2. Login con staff@company.com
3. ¿Dónde acabas? → /admin/dashboard ✅
4. ¿Ves todos los datos? → Sí ✅
```

### Test 3: Empresa
```
1. Logout
2. Login con empresa@company.com
3. ¿Dónde acabas? → /dashboard (normal) ✅
4. ¿Ves solo SUS datos? → Sí ✅
5. ¿Ves datos de otras empresas? → No ❌ (correcto)
```

---

## 🆘 TROUBLESHOOTING

### Error: "column "role" does not exist"
**Causa:** No ejecutaste el SQL completo
**Solución:** 
1. DROP TABLE users (elimina tabla malformada)
2. Vuelve a ejecutar TODO el SQL

### Error: "relation 'users' does not exist"
**Causa:** Probablemente DROP ejecutó pero CREATE no
**Solución:** Copia el script SQL desde `00_BD_RESET_COMPLETO_DESDE_CERO.sql` nuevamente y repite

### "Null value in column id"
**Causa:** El User ID del auth.users no existe
**Solución:**
1. Verifica que creaste el usuario en Supabase Auth
2. Copia el User ID CORRECTO del dashboard
3. Reemplaza en el SQL

### "No me redirige a /admin/dashboard"
**Causa:** La función `getUserRole()` retorna null
**Solución:**
1. En SQL Editor: `SELECT * FROM users WHERE email = 'admin@softcontrol.com';`
2. ¿Existe el registro? ¿Tiene role = 'superadmin'?
3. Si no, insert manual el registro

### "Permission denied (POLICY)"
**Causa:** RLS está bloqueando la query
**Solución:**
1. ¿El usuario tiene role correcto?
2. ¿Es la política correcta para esa tabla?
3. Verifica función `is_superadmin()` ejecutando: `SELECT is_superadmin();` como superadmin

---

## 📋 Checklist Final

- [ ] SQL script ejecutado sin errores
- [ ] 4 planes visibles en subscription_plans
- [ ] Usuario superadmin creado en auth.users
- [ ] Usuario superadmin insertado en tabla users
- [ ] Usuarios staff y empresa creados (opcional pero recomendado)
- [ ] Función getUserRole() actualizada en TypeScript
- [ ] dashboard.astro actualizado (usa 'empresa', no 'cliente')
- [ ] Test 1: SuperAdmin → /admin/dashboard ✅
- [ ] Test 2: Staff → /admin/dashboard ✅
- [ ] Test 3: Empresa → /dashboard ✅
- [ ] RLS funciona (empresa NO ve datos de otros)

---

## 🚀 ¡Listo!

Tu BD está limpia, segura y lista para producción.

**Próximos pasos:**
1. Integrar con Stripe (si lo necesitas)
2. Crear UI para gestionar usuarios (solo superadmin)
3. Agregar más features según necesites

---

**Script SQL:** `00_BD_RESET_COMPLETO_DESDE_CERO.sql`  
**Arquitectura:** `00_ARQUITECTURA_EXPLICADA.md`  
**Guía de instalación:** Este archivo

**¡Éxito! 🎉**
