# 🚀 QUICK START - INSTALACIÓN BD DESDE CERO

## ⏱️ 10 MINUTOS PARA TENER BD NUEVA Y FUNCIONANDO

### **PASO 1: Ejecutar SQL** (2 minutos)

1. Abre **Supabase** → **SQL Editor**
2. Abre archivo: `00_BD_RESET_COMPLETO_DESDE_CERO.sql`
3. **Copia TODO el contenido**
4. **Pega** en SQL Editor
5. **Ejecuta** (Ctrl+Enter o click "Execute")
6. **Espera** sin errores

✅ Si ves "All done" → SUCCESS

---

### **PASO 2: Crear SuperAdmin** (3 minutos)

**2.1 - En Supabase Auth:**
1. Dashboard → **Authentication** → **Add User**
2. Email: `admin@softcontrol.com`
3. Password: (elige uno)
4. **Auto confirm user**: ✅
5. Click **Create user**
6. **COPIA el User ID** (azul, en la tabla)

**2.2 - En SQL Editor:**
```sql
INSERT INTO users (id, email, full_name, role, is_active)
VALUES (
    'REEMPLAZA_CON_USER_ID_QUE_COPIASTE',
    'admin@softcontrol.com',
    'Admin SoftControl',
    'superadmin'::user_role,
    true
);
```

**Reemplaza** el User ID de Supabase Auth en el SQL

✅ Listo


---

### **PASO 3: Crear Usuarios de Prueba** (2 minutos)

**Usuario STAFF:**
```
Email: staff@company.com
```
Luego en SQL:
```sql
INSERT INTO users (id, email, full_name, role, is_active)
VALUES (
    'STAFF_USER_ID_DEL_AUTH',
    'staff@company.com',
    'Staff Support',
    'staff'::user_role,
    true
);
```

**Usuario EMPRESA:**
```
Email: empresa@company.com
```
Luego en SQL:
```sql
INSERT INTO users (id, email, full_name, role, is_active)
VALUES (
    'EMPRESA_USER_ID_DEL_AUTH',
    'empresa@company.com',
    'Empresa Test',
    'empresa'::user_role,
    true
);

-- Darle suscripción Free
INSERT INTO users_subscriptions (user_id, plan_id, status)
VALUES (
    'EMPRESA_USER_ID_DEL_AUTH',
    (SELECT id FROM subscription_plans WHERE name = 'Free'),
    'active'::subscription_status
);
```

✅ Listo

---

### **PASO 4: Probar** (1 minuto)

**Test 1: SuperAdmin**
```
1. Abre /login
2. Email: admin@softcontrol.com
3. Password: (la que pusiste)
4. Click LOGIN
5. Resultado esperado: Va a /admin/dashboard (global)
```

**Test 2: Staff**
```
1. Logout (si estás logueado)
2. Login con staff@company.com
3. Resultado esperado: Va a /admin/dashboard (su empresa)
```

**Test 3: Cliente**
```
1. Logout
2. Login con cliente@company.com
3. Resultado esperado: Queda en /dashboard (normal)
```

✅ Listo

---

## ✨ ¿Qué Debería Pasar?

### Usuario SuperAdmin ve:
```
- Dashboard Administrativo
- TODAS las empresas
- TODAS las estadísticas
- Botón "Gestionar Usuarios"
- Acceso completo
```

### Usuario Staff ve:
```
- Dashboard Administrativo
- Datos de TODAS las empresas (soporte)
- Estadísticas globales
- ❌ NO ve botón "Gestionar Usuarios"
- Puede crear products/licenses/clients
```

### Usuario Empresa ve:
```
- Dashboard Normal (cliente)
- SUS propios productos
- SUS propias licencias
- SUS propios clientes
- Su suscripción
- ❌ NO ve datos de otras empresas
- ❌ NO ve admin dashboard
```

---

## 🆘 Si Algo Sale Mal

### "No me redirige a /admin/dashboard"
```
Verificar:
1. Tabla users fue creada: SELECT * FROM users;
2. El usuario tiene role correcto: SELECT role FROM users WHERE email = '...';
3. Revisar console del navegador: F12 → Console
```

### "Error en SQL"
```
Copiar el error exacto
Ir a Supabase docs o revisar sintaxis del SQL
```

### "Login no funciona"
```
1. Verificar credenciales en Supabase Auth
2. Verificar que usuario existe en auth.users
3. Revisar console del navegador: F12 → Console
```

---

## 📊 Checklist

- [ ] Ejecuté `00_BD_RESET_COMPLETO_DESDE_CERO.sql`
- [ ] Sin errores de SQL
- [ ] Tabla `users` fue creada con role ENUM
- [ ] Creé usuario superadmin en Supabase Auth
- [ ] Inserté superadmin en tabla users con role='superadmin'
- [ ] Creé usuarios staff y empresa (opcional)
- [ ] Probé login con SuperAdmin → Va a /admin/dashboard
- [ ] Probé login con Staff → Va a /admin/dashboard
- [ ] Probé login con Empresa → Queda en /dashboard
- [ ] RLS funciona: empresa NO ve datos de otros
- [ ] TODO funciona ✅

---

## 🎯 Resumen

```
SQL Script (Reset + RLS) → BD nueva limpia
    ↓
SuperAdmin creado
    ↓
Login automático a dashboard correcto
    ↓
RLS protege datos según rol
    ↓
✅ FUNCIONA 100%
```

---

**¡Eso es! Listo en 10 minutos. 🚀**

**Últimas actualización:** 14 de diciembre de 2025  
**Versión:** 2.0 (BD Limpia desde Cero)  
**Status:** ✅ Production-ready
