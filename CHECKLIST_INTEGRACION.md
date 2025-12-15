# ✅ Checklist Rápido - BD Nueva Integrada

## 1. SQL Script Ejecutado ✓
- [ ] Entré a Supabase SQL Editor
- [ ] Copié TODO el contenido de `00_BD_RESET_COMPLETO_DESDE_CERO.sql`
- [ ] Ejecuté sin errores
- [ ] Vi "All done" al final

## 2. Trigger Creado ✓
- [ ] Ejecuté el script del trigger para `handle_new_user()`
- [ ] No hubo errores

## 3. Usuario Admin ✓
- [ ] Creé usuario admin@softcontrol.com en Auth
- [ ] Copié el UUID
- [ ] Actualicé el profile a role = 'superadmin'

## 4. Código TypeScript ✓
- [ ] `src/lib/supabase.ts` ✅ YA ACTUALIZADO AUTOMÁTICAMENTE
  - ✅ getProfile usa `profiles` en lugar de `users`
  - ✅ getClients filtra por `user_id`
  - ✅ createClient usa `user_id` en lugar de `created_by`
  - ✅ createProduct incluye `user_id`
  - ✅ createLicense genera `license_key` automáticamente
  - ✅ getUserRole retorna tipos correctos

## 5. Verificaciones SQL ✓

### Ejecuta en SQL Editor para verificar:

**Ver tablas creadas:**
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;
```
Debería ver: `clients`, `licenses`, `products`, `profiles`, `subscription_plans`, `user_subscriptions`

**Ver planes de suscripción:**
```sql
SELECT name, price_monthly, max_products, max_clients FROM subscription_plans ORDER BY price_monthly;
```
Debería ver: Free, Basic, Pro, Enterprise

**Ver tu admin:**
```sql
SELECT email, role, is_active FROM profiles WHERE email = 'admin@softcontrol.com';
```
Debería ser: `admin@softcontrol.com`, `superadmin`, `true`

**Verificar RLS activo:**
```sql
SELECT tablename, rowsecurity FROM pg_tables 
WHERE schemaname = 'public' AND rowsecurity = true;
```
Debería listar 6 tablas

**Ver políticas:**
```sql
SELECT tablename, policyname, cmd FROM pg_policies 
WHERE schemaname = 'public' 
ORDER BY tablename, policyname;
```
Debería haber ~20 políticas

## 6. Testear en la App ✓

### Login:
1. Ve a http://localhost:3000/login
2. Entra con: `admin@softcontrol.com` / `TU_PASSWORD`
3. Deberías ir al dashboard

### Crear Cliente:
1. Ve a Clientes → Crear Cliente
2. Llena el formulario
3. Debería guardarse sin errores

### Crear Producto:
1. Ve a Productos → Crear Producto
2. Debería guardarse con user_id automáticamente

### Crear Licencia:
1. Ve a Licencias → Crear Licencia
2. Debería generar license_key automáticamente

## 7. Verificar Seguridad (RLS) ✓

### En INCOGNITO (otro navegador/usuario):
1. Regístrate con otro email: `usuario@test.com`
2. Login con esa cuenta
3. Ve a Clientes
4. **NO DEBERÍAS VER** los clientes del admin
5. Solo deberías ver los SUYOS (si hay)

---

## 🚨 Si Algo No Funciona

**Síntoma: "Table profiles does not exist"**
- [ ] Verifica que el script SQL se ejecutó completamente
- [ ] Busca "profiles" en la tabla Table Editor

**Síntoma: "Permission denied on profiles"**
- [ ] RLS está bloqueando
- [ ] Verifica que el usuario está autenticado
- [ ] Verifica las políticas RLS existan

**Síntoma: "User role is not staff"**
- [ ] Tu usuario probablemente tiene role = 'user'
- [ ] Actualiza: `UPDATE profiles SET role = 'superadmin' WHERE email = 'tu@email.com'`

**Síntoma: Error en createClient/createProduct/createLicense**
- [ ] Verifica que user_id se pasa correctamente
- [ ] Código en `src/lib/supabase.ts` ✅ YA ESTÁ ACTUALIZADO

---

## 📞 Próximos Pasos Opcionales

**Crear más usuarios con roles:**
```sql
-- Staff
INSERT INTO profiles (id, email, full_name, role, is_active)
VALUES ('id-uuid-aqui', 'staff@company.com', 'Staff Member', 'staff', true);

-- Usuario normal
INSERT INTO profiles (id, email, full_name, role, is_active)
VALUES ('id-uuid-aqui', 'user@company.com', 'User Name', 'user', true);
```

**Crear suscripción para un usuario:**
```sql
INSERT INTO user_subscriptions (user_id, plan_id, status)
VALUES ('su-user-id', (SELECT id FROM subscription_plans WHERE name = 'Pro'), 'active');
```

---

**¡BD nueva lista y código sincronizado!** 🎉

Próximo: Testear login y funcionalidades básicas.
