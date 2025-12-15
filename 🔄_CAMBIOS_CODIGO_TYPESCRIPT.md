# 🔄 CAMBIOS EN CÓDIGO TYPESCRIPT - ADAPTACIÓN NUEVA BD

## 📋 Cambios Necesarios

Tu BD cambió de nombre en una columna:
- ❌ Antes: `role` con valores `'superadmin'`, `'staff'`, `'cliente'`
- ✅ Ahora: `role` ENUM con valores `'superadmin'`, `'staff'`, `'empresa'`

Solo 1 cambio crítico necesario.

---

## 🔴 CRÍTICO - Cambiar en `src/lib/supabase.ts`

### Función: `getUserRole()`

#### ANTES:
```typescript
export async function getUserRole(userId: string): Promise<'superadmin' | 'staff' | 'client' | null> {
    try {
        const profile = await getProfile(userId);
        return profile?.role || null;
    } catch (error) {
        console.error('Error getting user role:', error);
        return null;
    }
}
```

#### DESPUÉS:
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

**Cambios:**
- ✅ Tipo retorno: `'empresa'` en lugar de `'client'`
- ✅ Query directo: más eficiente (1 query, no 2)
- ✅ No depende de `getProfile()`

---

## 🟡 OPCIONAL - Cambios Menores

### Si tienes función `isSuperAdmin()`

#### ANTES:
```typescript
export async function isSuperAdmin(userId: string): Promise<boolean> {
    const profile = await getProfile(userId);
    return profile?.email === 'admin@softcontrol.com' || profile?.role === 'superadmin';
}
```

#### DESPUÉS:
```typescript
export async function isSuperAdmin(userId: string): Promise<boolean> {
    const { data, error } = await supabase
        .from('users')
        .select('role')
        .eq('id', userId)
        .single();
    
    if (error) return false;
    return data?.role === 'superadmin';
}
```

---

## ✅ VERIFICAR - Otros Archivos

### `src/pages/dashboard.astro`

Línea donde comparas el rol:

```typescript
// ✅ CORRECTO (sin cambios necesarios)
if (userRole === 'superadmin' || userRole === 'staff') {
    return Astro.redirect("/admin/dashboard");
}

// El resto se auto-filtra (si no es superadmin ni staff, es 'empresa')
```

No necesita cambios (el tipo de retorno se auto-actualiza).

---

### `src/components/Navbar.astro`

Si tienes comparaciones con role:

```typescript
// ✅ CORRECTO
if (userRole === 'superadmin') {
    // mostrar botón gestionar usuarios
}

if (userRole === 'superadmin' || userRole === 'staff') {
    // mostrar link admin dashboard
}

// Si llega aquí, es 'empresa' → mostrar nav normal
```

No necesita cambios.

---

## 🔍 BÚSQUEDA GLOBAL - Cambios a Hacer

En VS Code, **Find and Replace** (Ctrl+H):

### Buscar todas las referencias a `'cliente'`

```
Buscar: 'cliente'|"cliente"|`cliente`
```

**Si encuentras, cambia a:**
- ❌ `'cliente'` → ✅ `'empresa'`

**Lugares comunes:**
- `src/lib/supabase.ts`
- `src/pages/*.astro`
- `src/components/*.astro`
- Cualquier lugar con hardcoded `'cliente'`

---

## 📊 Tabla de Cambios

| Archivo | Cambio | Crítico | Recomendación |
|---------|--------|---------|-----------------|
| `src/lib/supabase.ts` | `getUserRole()` | ✅ SÍ | Hacer inmediatamente |
| `src/lib/supabase.ts` | `isSuperAdmin()` | 🟡 NO | Mejorar si existe |
| `src/pages/dashboard.astro` | Tipo retorno | 🟡 AUTO | Auto-actualiza |
| `src/components/Navbar.astro` | Comparaciones | 🟡 AUTO | Auto-actualiza |
| Código general | 'cliente' → 'empresa' | 🟡 NO | Buscar & reemplazar |

---

## 🚀 PASO A PASO

### 1. Actualizar `getUserRole()`
1. Abre `src/lib/supabase.ts`
2. Busca función `getUserRole`
3. Reemplaza con versión DESPUÉS
4. Guarda

### 2. Actualizar tipo TypeScript
1. El compilador auto-detecta cambio
2. No hay que hacer nada más
3. Los `import` de tipos se auto-actualizan

### 3. Verificar comparaciones
1. Busca: `=== 'cliente'`
2. Reemplaza: `=== 'empresa'`
3. En todo el código

### 4. Verificar código BD
1. En SQL: `WHERE role = 'empresa'::user_role` ✅
2. Tu BD ya tiene ENUM correcto
3. No hay conflicto

### 5. Compilar
```bash
npm run build
# o
yarn build
```

Si no hay errores de TypeScript → **LISTO** ✅

---

## ⚠️ Atención a Errores TypeScript

Si ves error como:
```
Type '"cliente"' is not assignable to type '"superadmin" | "staff" | "empresa"'
```

→ Significa que hay un lugar con hardcoded `'cliente'`

**Solución:**
1. Copia el error
2. Haz click en el archivo
3. Reemplaza `'cliente'` por `'empresa'`

---

## 🧪 Verificación Final

### Ejecuta estas queries en Supabase para verificar:

```sql
-- Ver la tabla users estructura
SELECT column_name, data_type FROM information_schema.columns 
WHERE table_name = 'users' AND column_name = 'role';
```

Debe mostrar:
```
column_name | data_type
────────────┼──────────
role        | user_role
```

```sql
-- Ver valores posibles del ENUM
SELECT enum_range(NULL::user_role);
```

Debe mostrar:
```
{superadmin,staff,empresa}
```

---

## 💡 Resumen Cambios

### Críticos (Hacer ahora):
- ✅ Actualizar `getUserRole()` en `src/lib/supabase.ts`
- ✅ Cambiar retorno de tipos: `'cliente'` → `'empresa'`

### Auto-Actualizados (Sin hacer):
- ✅ `dashboard.astro` - auto-detecta tipo nuevo
- ✅ `Navbar.astro` - auto-detecta tipo nuevo
- ✅ Todas las comparaciones `if (userRole === ...)`

### Búsqueda Global (Hacer si encuentras):
- ✅ Find `'cliente'` en todo el código
- ✅ Reemplazar por `'empresa'`

---

## ✅ Checklist

- [ ] Abre `src/lib/supabase.ts`
- [ ] Busca `getUserRole()`
- [ ] Reemplaza función completa con versión DESPUÉS
- [ ] Guarda archivo
- [ ] Ejecuta `npm run build` (o yarn build)
- [ ] Sin errores TypeScript ✅
- [ ] Busca globalmente `'cliente'`
- [ ] Reemplaza por `'empresa'` si encuentras
- [ ] Vuelve a compilar
- [ ] ✅ TODO OK

---

## 🎉 Listo

Tu código ya está listo para la nueva BD.

No hay migraciones complejas. Solo cambios de nombres en tipos.

**Tiempo total:** 5 minutos

---

**Últimas actualizaciones:** 14 de diciembre de 2025  
**Versión:** 1.0  
**Status:** ✅ Completado
