# 🎬 TUTORIAL VISUAL - INSTALACIÓN EN 10 MINUTOS

## ⏱️ Timeline

```
0:00 - Inicio
1:30 - Copiar SQL
2:00 - Pegar en Supabase
2:30 - Ejecutar script
3:00 - Crear usuario Auth
4:00 - Insertar en BD
5:00 - Verificaciones
6:00 - Crear usuarios prueba
7:00 - Actualizar TypeScript
8:00 - Probar logins
9:00 - RLS verification
10:00 - ✅ COMPLETO
```

---

## 🎥 PASO 1: Preparación (0:00 - 1:00)

### Pantalla 1: Abrir proyecto
```
VS Code
└─ Abre carpeta: mini-crm
    └─ Ves estructura:
        ├─ src/
        ├─ 00_BD_RESET_COMPLETO_DESDE_CERO.sql ⭐
        └─ guías (.md)
```

### Pantalla 2: Abrir Supabase
```
Browser
└─ Abre: https://supabase.com
    └─ Login
    └─ Selecciona tu proyecto
    └─ Ve a: SQL Editor
```

---

## 🎥 PASO 2: Ejecutar Script (1:00 - 3:00)

### Pantalla 3: Copiar SQL
```
VS Code - Archivo: 00_BD_RESET_COMPLETO_DESDE_CERO.sql
└─ Ctrl+A (Select All)
└─ Ctrl+C (Copy)
└─ Ves: 500+ líneas seleccionadas
```

### Pantalla 4: Pegar en Supabase
```
Supabase - SQL Editor
└─ Click en editor (área blanca)
└─ Ctrl+V (Paste)
└─ Ves: TODO el script pegado
```

### Pantalla 5: Ejecutar
```
Supabase SQL Editor
└─ Click "Execute" (botón azul arriba)
└─ ESPERAR... (spinning loader)
└─ Resultado: "All done" ✅
└─ Duración: ~2 segundos
```

---

## 🎥 PASO 3: Crear SuperAdmin (3:00 - 4:30)

### Pantalla 6: Authentication → Add User
```
Supabase Dashboard
└─ Click "Authentication" (left menu)
└─ Click "Users" (tab)
└─ Click "Add user" (green button)
```

### Pantalla 7: Llenar formulario
```
Add User dialog
├─ Email: admin@softcontrol.com
├─ Password: (elige algo seguro)
├─ Auto confirm user: ✅ (CHECK)
└─ Click "Create user"
```

### Pantalla 8: Copiar User ID
```
Supabase Users list
└─ Ves fila nueva: admin@softcontrol.com
└─ Columna User ID: (uuid azul) ← COPIA ESTO
└─ Ej: 123e4567-e89b-12d3-a456-426614174000
```

### Pantalla 9: Insertar en tabla users
```
Supabase SQL Editor
└─ Limpia editor anterior
└─ Escribe:
   
   INSERT INTO users (id, email, full_name, role, is_active)
   VALUES (
       '123e4567-e89b-12d3-a456-426614174000', ← PEGA USER ID AQUÍ
       'admin@softcontrol.com',
       'Admin SoftControl',
       'superadmin'::user_role,
       true
   );

└─ Click Execute
└─ Resultado: "1 row inserted" ✅
```

---

## 🎥 PASO 4: Verificar Instalación (4:30 - 5:30)

### Pantalla 10: Ver planes
```
Supabase SQL Editor
└─ Query:
   SELECT name, price_monthly FROM subscription_plans;

└─ RESULTADO:
   ┌──────────┬───────────────┐
   │ name     │ price_monthly │
   ├──────────┼───────────────┤
   │ Free     │ 0.00          │
   │ Basic    │ 29.99         │
   │ Pro      │ 99.99         │
   │ Enterprise │ 0.00        │
   └──────────┴───────────────┘

✅ 4 planes correctos
```

### Pantalla 11: Ver usuarios
```
Supabase SQL Editor
└─ Query:
   SELECT email, role FROM users;

└─ RESULTADO:
   ┌────────────────────────┬────────────┐
   │ email                  │ role       │
   ├────────────────────────┼────────────┤
   │ admin@softcontrol.com  │ superadmin │
   └────────────────────────┴────────────┘

✅ Superadmin creado
```

### Pantalla 12: Ver políticas
```
Supabase SQL Editor
└─ Query:
   SELECT COUNT(*) FROM pg_policies;

└─ RESULTADO: 20+

✅ RLS habilitado
```

---

## 🎥 PASO 5: Usuarios Prueba (5:30 - 6:30)

### Pantalla 13: Crear STAFF
```
Supabase Auth → Add User
└─ Email: staff@company.com
└─ Copy User ID
└─ SQL Insert con rol = 'staff'
└─ Execute
✅ Staff creado
```

### Pantalla 14: Crear EMPRESA
```
Supabase Auth → Add User
└─ Email: empresa@company.com
└─ Copy User ID
└─ SQL Insert con rol = 'empresa'
└─ Execute
✅ Empresa creado

Luego:
└─ Crear suscripción Free para empresa
   INSERT INTO users_subscriptions ...
✅ Suscripción asignada
```

---

## 🎥 PASO 6: Actualizar Código (6:30 - 7:30)

### Pantalla 15: Abrir supabase.ts
```
VS Code
└─ Abre: src/lib/supabase.ts
└─ Busca: getUserRole
└─ Ve función actual
```

### Pantalla 16: Reemplazar función
```
VIEJO:
export async function getUserRole(userId: string): Promise<'superadmin' | 'staff' | 'client' | null> {
    const profile = await getProfile(userId);
    return profile?.role || null;
}

NUEVO:
export async function getUserRole(userId: string): Promise<'superadmin' | 'staff' | 'empresa' | null> {
    try {
        const { data, error } = await supabase
            .from('users')
            .select('role')
            .eq('id', userId)
            .single();
        if (error) return null;
        return data?.role || null;
    } catch (error) {
        return null;
    }
}

└─ Ctrl+S (Save)
```

### Pantalla 17: Compilar
```
Terminal
└─ npm run build
└─ ESPERAR... (compiling)
└─ Resultado: "built successfully" ✅
└─ O: yarn build
```

---

## 🎥 PASO 7: Probar Login (7:30 - 8:30)

### Pantalla 18: Abrir localhost
```
Browser
└─ http://localhost:3000
└─ Ves página login
```

### Pantalla 19: Test SuperAdmin
```
Login Page
├─ Email: admin@softcontrol.com
├─ Password: (la que pusiste)
├─ Click "Login"
└─ RESULTADO: ✅ Redirect a /admin/dashboard
   └─ Ves stats globales
   └─ Ves botón "Gestionar Usuarios"
```

### Pantalla 20: Test Staff
```
Logout (arriba derecha)
└─ Click "Logout"

Login Page
├─ Email: staff@company.com
├─ Password: (la que pusiste)
├─ Click "Login"
└─ RESULTADO: ✅ Redirect a /admin/dashboard
   └─ Ves stats globales
   └─ ❌ NO ves botón "Gestionar Usuarios"
```

### Pantalla 21: Test Empresa
```
Logout

Login Page
├─ Email: empresa@company.com
├─ Password: (la que pusiste)
├─ Click "Login"
└─ RESULTADO: ✅ Queda en /dashboard (normal)
   └─ Ves "Dashboard Normal"
   └─ ❌ NO ves Admin Dashboard
```

---

## 🎥 PASO 8: Verificar RLS (8:30 - 9:30)

### Pantalla 22: Console debug (F12)
```
Browser DevTools
└─ Pestaña: Console
└─ Ves logs de authenticación
└─ NO hay errores 403 Forbidden ✅
```

### Pantalla 23: Verificar queries RLS
```
Supabase SQL Editor
└─ Query como EMPRESA (SELECT * FROM products;)
   └─ RESULTADO: SUS products solamente
   
└─ Query como STAFF (SELECT * FROM products;)
   └─ RESULTADO: TODOS los products

└─ Query como EMPRESA (SELECT * FROM users;)
   └─ RESULTADO: ERROR 403 Forbidden ✅
   └─ (Correcto, no puede ver tabla users)
```

---

## 🎥 PASO 9: Final (9:30 - 10:00)

### Pantalla 24: Checklist completo
```
✅ SQL ejecutado sin errores
✅ 4 planes creados
✅ Superadmin creado
✅ Usuarios prueba creados
✅ Código actualizado
✅ Compilado sin errores
✅ SuperAdmin login → /admin/dashboard
✅ Staff login → /admin/dashboard
✅ Empresa login → /dashboard
✅ RLS funciona (bloquea datos)
✅ TODO FUNCIONA
```

### Pantalla 25: Celebración
```
🎉 ¡BD COMPLETAMENTE NUEVA!
✅ Limpia, segura, escalable
✅ Production-ready
✅ En 10 minutos

PRÓXIMOS PASOS:
└─ Integrar Stripe (sin cambios BD)
└─ Crear UI gestión usuarios
└─ Agregar más features
```

---

## 📋 Resumen Rápido

```
TIEMPO        ACCIÓN
────────────────────────────────
0:00-1:00     Preparar (abrir archivos)
1:00-2:00     Copiar y pegar SQL
2:00-3:00     Ejecutar script
3:00-4:00     Crear usuario SuperAdmin
4:00-5:00     Insertar en BD
5:00-6:00     Verificar instalación
6:00-7:00     Crear usuarios prueba
7:00-8:00     Actualizar código TypeScript
8:00-9:00     Probar todos los logins
9:00-10:00    Verificar RLS funciona
────────────────────────────────
✅ TOTAL: 10 MINUTOS
```

---

## 🎯 Notas Importantes

**No olvides:**
- 📌 COPIAR el User ID de Supabase Auth (uuid azul)
- 📌 REEMPLAZAR en SQL el User ID por el real
- 📌 GUARDAR archivo TypeScript después de editar
- 📌 COMPILAR después de cambios en código
- 📌 ESPERAR respuesta SQL antes de siguiente paso

**Si algo falla:**
- 🔍 Revisa error exacto
- 📖 Lee sección Troubleshooting
- 🔄 Repite último paso
- 📞 Consulta documentación

---

## 🎬 Versión Más Lenta (30 minutos)

Si prefieres ir más lento:

```
1. Lee 00_ARQUITECTURA_EXPLICADA.md (entender)
2. Lee 01_GUIA_INSTALACION_PASO_A_PASO.md (pasos)
3. Ejecuta SQL (sin apresuramiento)
4. Crea usuarios (verifica cada paso)
5. Prueba RLS (entiende cómo funciona)
6. Actualiza código (entiende cambios)
7. Estudia documentación (aprende bien)
```

Total: 30 minutos + aprendizaje

---

## 🚀 ¡Listo para empezar!

```
Elige tu velocidad:
├─ ⚡ RÁPIDO: 10 minutos (este tutorial)
├─ 🚗 NORMAL: 20 minutos (QUICK_START)
└─ 🚶 LENTO: 30+ minutos (todas las guías)
```

**¡Éxito! 🎉**

---

**Última actualización:** 14 de diciembre de 2025  
**Versión:** 1.0 Visual  
**Status:** ✅ Completado
