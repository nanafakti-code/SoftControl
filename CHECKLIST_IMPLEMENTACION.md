# ✅ CHECKLIST DE IMPLEMENTACIÓN - TABLA USERS CON ROLES

## 📋 Pre-Implementación (Antes de ejecutar SQL)

- [ ] Hacer backup de la BD actual (por si acaso)
- [ ] Leer `IMPLEMENTACION_USUARIOS_ROLES.md`
- [ ] Leer `GUIA_ROLES_VISUAL.md`
- [ ] Tener acceso a Supabase SQL Editor
- [ ] Conocer el email de SuperAdmin (admin@softcontrol.com)

---

## 🔧 Fase 1: Ejecutar SQL en Supabase

### Paso 1.1: Crear tabla users
- [ ] Abrir Supabase > SQL Editor
- [ ] Copiar script desde `EJECUTAR_MIGRACION_USERS.sql` (PASO 1)
- [ ] Ejecutar en SQL Editor
- [ ] Verificar que tabla `users` se creó:
  ```sql
  SELECT * FROM users LIMIT 1;
  ```

### Paso 1.2: Crear índices
- [ ] Copiar PASO 2 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar índices
- [ ] Verificar:
  ```sql
  SELECT indexname FROM pg_indexes WHERE tablename = 'users';
  ```

### Paso 1.3: Habilitar RLS
- [ ] Copiar PASO 3 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar
- [ ] Verificar:
  ```sql
  SELECT tablename, rowsecurity FROM pg_tables WHERE tablename = 'users';
  -- Debe mostrar rowsecurity = true
  ```

### Paso 1.4: Crear políticas RLS
- [ ] Copiar PASO 4 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar todas las políticas
- [ ] Verificar:
  ```sql
  SELECT policyname FROM pg_policies WHERE tablename = 'users';
  -- Debe mostrar varias políticas
  ```

### Paso 1.5: Crear trigger
- [ ] Copiar PASO 5 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar trigger
- [ ] Verificar:
  ```sql
  SELECT * FROM pg_trigger WHERE tgname LIKE '%users%';
  ```

### Paso 1.6: Migrar datos de profiles
- [ ] Copiar PASO 6 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar migración
- [ ] Verificar:
  ```sql
  SELECT COUNT(*) FROM users;
  SELECT role, COUNT(*) FROM users GROUP BY role;
  ```

### Paso 1.7: Actualizar referencias en otras tablas
- [ ] Copiar PASO 7 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar cambios de FK
- [ ] Verificar:
  ```sql
  SELECT constraint_name FROM information_schema.table_constraints 
  WHERE table_name='clients' AND constraint_type='FOREIGN KEY';
  ```

### Paso 1.8: Actualizar políticas existentes
- [ ] Copiar PASO 8 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar nuevas políticas
- [ ] Verificar:
  ```sql
  SELECT policyname FROM pg_policies 
  WHERE tablename IN ('subscription_plans', 'user_subscriptions', 'clients')
  ORDER BY tablename;
  ```

### Paso 1.9: Asignar SuperAdmin
- [ ] Copiar PASO 9 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar UPDATE
- [ ] Verificar:
  ```sql
  SELECT id, email, full_name, role 
  FROM users 
  WHERE role = 'superadmin';
  -- Debe mostrar admin@softcontrol.com
  ```

### Paso 1.10: Verificación final
- [ ] Copiar PASO 10 de `EJECUTAR_MIGRACION_USERS.sql`
- [ ] Ejecutar todos los SELECT de verificación
- [ ] Todos deben tener resultados esperados

---

## 🧹 Fase 2: Limpiar Base de Datos (Opcional)

### Solo si todo funciona correctamente:

- [ ] Verificar que RLS funciona (usuarios ven datos correctos)
- [ ] Verificar que dashboards cargan sin errores
- [ ] Hacer nuevo backup
- [ ] (Opcional) Dropear tabla profiles:
  ```sql
  DROP TABLE IF EXISTS profiles CASCADE;
  ```

---

## 🚀 Fase 3: Pruebas Funcionales

### Test 1: Acceso SuperAdmin

- [ ] Iniciar sesión con `admin@softcontrol.com`
- [ ] Verificar que dashboard redirige a `/admin/dashboard`
- [ ] Ver botón "Dashboard Administrativo"
- [ ] Ver botón "Gestionar Usuarios"
- [ ] Acceder a `/admin/dashboard`
  - [ ] Ver todas las empresas
  - [ ] Ver estadísticas globales
  - [ ] Ver plan distribution
- [ ] Acceder a `/admin/users`
  - [ ] Ver lista de todos los usuarios
  - [ ] Ver selector de roles
  - [ ] Poder cambiar rol de un usuario
  - [ ] Ver cambio reflejado inmediatamente

### Test 2: Acceso Staff

- [ ] Crear usuario con `role = 'staff'`
- [ ] Iniciar sesión con ese usuario
- [ ] Verificar que dashboard redirige a `/admin/dashboard`
- [ ] Ver botón "Dashboard Administrativo"
- [ ] ❌ NO ver botón "Gestionar Usuarios"
- [ ] Acceder a `/admin/dashboard`
  - [ ] Ver solo su empresa
  - [ ] Ver clientes de su empresa
  - [ ] ❌ NO ver otras empresas
- [ ] Intentar acceder a `/admin/users`
  - [ ] Debe redirigir a `/admin/dashboard`

### Test 3: Acceso Cliente

- [ ] Crear usuario con `role = 'cliente'` (defecto)
- [ ] Iniciar sesión con ese usuario
- [ ] ❌ NO ver botón "Dashboard Administrativo"
- [ ] Dashboard redirige a `/dashboard` (normal)
- [ ] Verificar que puede:
  - [ ] Ver sus clientes
  - [ ] Crear clientes
  - [ ] Editar sus clientes
  - [ ] Ver sus productos
  - [ ] Ver sus licencias
  - [ ] Respetar límites de plan
- [ ] Intentar acceder a `/admin/*`
  - [ ] Debe redirigir a `/dashboard`

### Test 4: Datos y RLS

- [ ] Crear 2 usuarios cliente de diferentes empresas
- [ ] Usuario A intenta ver datos de Usuario B
  - [ ] ❌ NO debe ver clientes de B
  - [ ] ❌ NO debe ver productos de B
  - [ ] ❌ NO debe ver licencias de B
- [ ] SuperAdmin ve datos de ambos
  - [ ] ✅ VE clientes de A
  - [ ] ✅ VE clientes de B
  - [ ] ✅ VE ambas empresas

---

## 📊 Fase 4: Verificación de Datos

### Ejecutar en SQL Editor:

```sql
-- 1. Ver estructura de tabla users
\d users

-- 2. Contar usuarios por rol
SELECT role, COUNT(*) FROM users GROUP BY role;

-- 3. Ver usuarios sin asignar (role = 'cliente')
SELECT email, company, role FROM users WHERE role = 'cliente';

-- 4. Verificar SuperAdmin
SELECT email, role FROM users WHERE role = 'superadmin';

-- 5. Verificar Staff
SELECT email, company, role FROM users WHERE role = 'staff';

-- 6. Ver referencia de clients
SELECT COUNT(*) as "Clientes sin creator" FROM clients WHERE created_by IS NULL;

-- 7. Ver referencia de user_subscriptions
SELECT COUNT(*) as "Suscripciones sin usuario" FROM user_subscriptions WHERE user_id IS NULL;

-- 8. Ver políticas RLS
SELECT policyname, tablename FROM pg_policies WHERE tablename IN ('users', 'clients', 'subscription_plans') ORDER BY tablename;

-- 9. Ver triggers
SELECT tgname, tgrelname FROM pg_trigger WHERE tgrelname IN ('users', 'subscription_plans', 'user_subscriptions') ORDER BY tgrelname;

-- 10. Ver índices
SELECT indexname FROM pg_indexes WHERE tablename = 'users';
```

### Resultados esperados:

| Query | Resultado esperado |
|-------|-------------------|
| Contar por rol | Al menos 1 'superadmin', múltiples 'cliente' |
| SuperAdmin | admin@softcontrol.com con role='superadmin' |
| Clientes sin creator | 0 (no debe haber huérfanos) |
| Suscripciones sin usuario | 0 (no debe haber huérfanas) |
| Políticas RLS | Mínimo 5 por tabla |
| Triggers | 1 para cada tabla con updated_at |
| Índices | idx_users_email, idx_users_role, etc. |

---

## 🔐 Fase 5: Verificación de Seguridad

### Simular accesos no autorizados:

```sql
-- NOTA: Estos tests muestran que RLS funciona correctamente

-- 1. Como usuario cliente, intentar ver clientes de otro
-- (Debería no devolver nada si RLS funciona)
SELECT * FROM clients WHERE created_by != auth.uid();

-- 2. Como usuario cliente, intentar actualizar cliente de otro
-- (Debería fallar si RLS funciona)
UPDATE clients SET name = 'Hacked' WHERE created_by != auth.uid();

-- 3. Ver que SuperAdmin puede acceder a todo
-- (Debería devolver todos los registros)
SELECT COUNT(*) FROM users WHERE role = 'superadmin';
```

---

## 🆘 Fase 6: Troubleshooting

Si algo sale mal:

### Error: "Tabla users no existe"
```sql
-- Verificar
SELECT * FROM information_schema.tables WHERE table_name = 'users';

-- Si no existe, ejecutar de nuevo PASO 1 de EJECUTAR_MIGRACION_USERS.sql
```

### Error: "Violación de constraint"
```sql
-- Verificar qué constraint
SELECT constraint_name FROM information_schema.table_constraints WHERE table_name = 'users';

-- Verificar valores únicos
SELECT email, COUNT(*) FROM users GROUP BY email HAVING COUNT(*) > 1;
```

### Error: "Falta de permisos"
```sql
-- Verificar que RLS está habilitado
SELECT tablename, rowsecurity FROM pg_tables WHERE tablename = 'users';

-- Verificar que tienes rol correcto
SELECT current_user, role FROM auth.users LIMIT 1;
```

### Error: "RLS bloqueando todo"
```sql
-- Temporalmente deshabilitar RLS (SOLO PARA DEBUG)
ALTER TABLE users DISABLE ROW LEVEL SECURITY;

-- Ver si funciona sin RLS
SELECT * FROM users;

-- Reabilitar RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Revisar políticas
SELECT policyname FROM pg_policies WHERE tablename = 'users';
```

---

## ✨ Fase 7: Post-Implementación

- [ ] Cambiar contraseña de admin@softcontrol.com (si es necesario)
- [ ] Crear usuarios staff para cada empresa
- [ ] Asignar rolsa a usuarios existentes
- [ ] Documentar nombres de superadmin en sistema
- [ ] Establecer procedimiento para cambiar roles
- [ ] Entrenar al equipo en nuevo sistema

---

## 📝 Documentación

Archivos creados para referencia:
- [ ] `IMPLEMENTACION_USUARIOS_ROLES.md` - Resumen ejecutivo
- [ ] `USUARIOS_ROLES_MIGRACION.md` - Documentación técnica
- [ ] `GUIA_ROLES_VISUAL.md` - Guía visual y diagramas
- [ ] `EJECUTAR_MIGRACION_USERS.sql` - Script paso a paso
- [ ] `users_refactor_migration.sql` - Script completo

---

## 🎉 Finalización

Cuando TODO esté ✅:

```
✅ Tabla users creada
✅ Datos migrados
✅ RLS funcionando
✅ SuperAdmin asignado
✅ Tests pasados
✅ Documentación leída
```

### Puedes:
- 🚀 Usar la aplicación en producción
- 👥 Crear nuevos usuarios con roles
- 🔐 Confiar en que RLS protege los datos
- 📊 Ver dashboards según rol

---

**Checklist Version:** 1.0  
**Fecha:** 14 de diciembre de 2025  
**Estado:** Listo para usar
