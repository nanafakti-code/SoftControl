# 🚀 Guía de Implementación - Sistema de Roles

## 📋 Resumen de Cambios

Se ha implementado un sistema completo de roles y permisos (SuperAdmin, Staff, Client) similar al de la aplicación Flutter. El sistema proporciona:

- **Dashboard administrativo** para SuperAdmin y Staff
- **Gestión de usuarios** (solo SuperAdmin)
- **Gestión de empresas** con detalles y estadísticas
- **Control de acceso** basado en roles
- **Navegación dinámica** según permisos

---

## 🎯 Roles Implementados

### 1️⃣ **SuperAdmin** (admin@softcontrol.com)
- Ver todas las empresas y estadísticas globales
- Gestionar usuarios (crear, editar, cambiar roles)
- Ver detalles de cada empresa
- Acceso completo al panel administrativo

### 2️⃣ **Staff**
- Ver todas las empresas y estadísticas globales
- Ver detalles de cada empresa
- **NO** puede gestionar usuarios
- Acceso al panel administrativo (sin sección de usuarios)

### 3️⃣ **Client** (Empresa)
- Ver solo sus propios datos
- Gestionar sus clientes, productos, licencias
- Ver su plan y actualizar
- Dashboard personalizado por empresa

---

## 📁 Archivos Creados

```
src/
├── pages/
│   ├── admin/
│   │   ├── dashboard.astro           ← Panel administrativo
│   │   ├── users.astro               ← Gestión de usuarios
│   │   └── company/
│   │       └── [companyId].astro     ← Detalle de empresa
│   ├── dashboard.astro               ← Dashboard (modificado)
│   └── ...
├── components/
│   └── Navbar.astro                  ← Navbar (modificado)
└── lib/
    └── supabase.ts                   ← Nuevas funciones (añadidas)
```

---

## 🔧 Funciones Nuevas en `supabase.ts`

### Determinación de Rol
```typescript
getUserRole(userId: string) → Promise<'superadmin' | 'staff' | 'client' | null>
isSuperAdmin(userId: string) → Promise<boolean>
```

### Datos Globales
```typescript
getGlobalStatistics() → {
    totalClients: number
    totalProducts: number
    activeLicenses: number
    activeSubscriptions: number
}

getAllCompanies() → Company[]
getCompanySalesData(companyId?: string) → Sale[]
```

---

## 📊 Vistas por Rol

### SuperAdmin Dashboard
- ✅ Total Empresas
- ✅ Total Clientes (global)
- ✅ Total Productos (global)
- ✅ Licencias Activas
- ✅ Distribución de Planes
- ✅ Tabla de Empresas con Planes e Ingresos
- ✅ Botón "Gestionar Usuarios"

### Staff Dashboard
- ✅ Mismo que SuperAdmin
- ❌ Sin botón "Gestionar Usuarios"
- ❌ Sin acceso a `/admin/users`

### Client Dashboard
- ✅ Su Plan Actual
- ✅ Sus Clientes (con límite del plan)
- ✅ Sus Productos (con límite del plan)
- ✅ Sus Licencias Activas
- ✅ Links a gestionar recursos

---

## 🔐 Control de Acceso

### Rutas Protegidas

| Ruta | SuperAdmin | Staff | Client |
|------|:----------:|:-----:|:------:|
| `/admin/dashboard` | ✅ | ✅ | ❌ |
| `/admin/users` | ✅ | ❌ | ❌ |
| `/admin/company/[id]` | ✅ | ✅ | ❌ |
| `/dashboard` | ↪️ admin | ↪️ admin | ✅ |
| `/clients` | ❌ | ❌ | ✅ |
| `/products` | ❌ | ❌ | ✅ |
| `/pricing` | ❌ | ❌ | ✅ |

*↪️ = Redirige a /admin/dashboard*

---

## 📱 Navegación

### SuperAdmin/Staff (Desktop)
```
Logo → /admin/dashboard
├─ Admin → /admin/dashboard
└─ Usuarios → /admin/users (solo SuperAdmin)
```

### SuperAdmin/Staff (Mobile)
- Hamburger menu con las mismas opciones

### Client (Desktop)
```
Logo → /dashboard
├─ Dashboard → /dashboard
├─ Clientes → /clients
├─ Productos → /products
├─ Licencias → /licenses
└─ Planes → /pricing
```

### Client (Mobile)
- Hamburger menu con las mismas opciones

---

## 🧪 Cómo Probar

### 1. Como SuperAdmin

```bash
# Login como admin@softcontrol.com
1. Ir a /login
2. Email: admin@softcontrol.com
3. Contraseña: [la que tengas configurada]
4. Deberías ver: Dashboard Administrativo
5. Podrás:
   ✅ Ver todas las empresas
   ✅ Ver botón "Gestionar Usuarios"
   ✅ Acceder a /admin/users
   ✅ Ver detalles de empresas
```

### 2. Como Staff

```bash
# Crea un usuario con rol 'staff' en Supabase
1. En SuperAdmin → Gestionar Usuarios
2. Crea nuevo usuario o cambiar rol existente a 'staff'
3. Login con ese usuario
4. Deberías ver: Dashboard Administrativo
5. Podrás:
   ✅ Ver todas las empresas
   ❌ No ver botón "Gestionar Usuarios"
   ❌ Si intentas /admin/users → Redirección a /admin/dashboard
```

### 3. Como Client

```bash
# Usuario normal (role = 'client' o NULL)
1. Login con un usuario cliente normal
2. Deberías ver: Dashboard de Empresa
3. Podrás:
   ✅ Ver solo tus datos
   ✅ Gestionar clientes, productos, licencias
   ❌ No ver /admin/dashboard
   ❌ Si intentas /admin/dashboard → Redirección a /dashboard
```

---

## ⚙️ Configuración en Supabase

### Campo `role` en `profiles`

Asegúrate de que el campo existe con valores:

```sql
-- Verificar/actualizar roles
UPDATE profiles SET role = 'superadmin' WHERE email = 'admin@softcontrol.com';
UPDATE profiles SET role = 'staff' WHERE id = '[staff_user_id]';
UPDATE profiles SET role = 'client' WHERE role IS NULL OR role = '';
```

### RLS Policies

No se requieren cambios en RLS. El sistema funciona con:
- Autenticación de Supabase (tablas protegidas por userid)
- Validación servidor-side en Astro
- Redirecciones automáticas

---

## 📊 Datos Mostrados en Admin Dashboard

### Tarjetas de Estadísticas
- Total Empresas (clientes)
- Total Clientes (de todas las empresas)
- Total Productos (de todas las empresas)
- Licencias Activas (de todas las empresas)

### Distribución de Planes
Grid mostrando:
- Nombre del plan
- Cantidad de empresas con ese plan
- Ingresos totales mensuales por plan

### Tabla de Empresas
Columnas:
- Nombre de la empresa
- Email de contacto
- Plan actual
- Precio mensual
- Estado de suscripción
- Fecha de inicio
- Botón "Ver" (detalles)

---

## 🔄 Flujo de Autenticación

```
┌─ Login ─────────────────────────────┐
│                                     │
│ ├─ Email: admin@softcontrol.com     │
│ ├─ Password: ****                   │
│ └─ [Iniciar Sesión]                 │
│                                     │
└─────────────────────────────────────┘
           │
           ↓
┌─ Verificar en Supabase ─────────────┐
│                                     │
│ ├─ ¿Email es admin@softcontrol.com? │
│ │   Sí → role = 'superadmin'       │
│ │   No → obtener role de profiles   │
│ └─                                  │
│                                     │
└─────────────────────────────────────┘
           │
           ↓
┌─ Redireccionar según rol ───────────┐
│                                     │
│ ├─ SuperAdmin/Staff → /admin/...   │
│ ├─ Client → /dashboard              │
│ └─                                  │
│                                     │
└─────────────────────────────────────┘
```

---

## 🐛 Troubleshooting

### Problema: No puedo acceder a /admin/dashboard

**Solución:**
1. Verifica tu rol en `profiles.role`
2. Solo SuperAdmin y Staff pueden acceder
3. Si eres Cliente, se redirige a `/dashboard`

### Problema: No veo el botón "Gestionar Usuarios"

**Solución:**
1. Verifica que tu rol sea 'superadmin'
2. El rol 'staff' NO tiene acceso a usuarios
3. Actualiza tu perfil en Supabase si es necesario

### Problema: Las estadísticas no se actualizan

**Solución:**
1. Recarga la página (F5 o Cmd+R)
2. Las estadísticas se cargan al renderizar el servidor
3. Si aún no actualiza, revisa los logs del servidor

---

## 📚 Documentación Adicional

Ver [SISTEMA_ROLES_PERMISOS.md](SISTEMA_ROLES_PERMISOS.md) para:
- Documentación técnica completa
- Detalles de implementación
- Funciones de base de datos
- Ejemplos de código

---

## ✅ Checklist de Verificación

- [ ] Login como SuperAdmin funciona
- [ ] Dashboard administrativo muestra empresas
- [ ] Botón "Gestionar Usuarios" visible (solo SuperAdmin)
- [ ] Cambiar rol de usuario funciona
- [ ] Login como Staff muestra admin pero sin usuarios
- [ ] Login como Client muestra dashboard normal
- [ ] Redirecciones funcionan correctamente
- [ ] Navbar muestra opciones correctas según rol
- [ ] Acceso a rutas protegidas redirige correctamente
- [ ] Mobile menu funciona para todos los roles

---

## 🚀 Próximos Pasos (Opcional)

1. **Auditoría:** Registrar cambios realizados por admins
2. **Filtros:** Filtrar empresas por plan, estado, fecha
3. **Exportación:** Descargar datos de empresas en CSV/PDF
4. **Gráficas:** Visualizar ingresos, crecimiento, tendencias
5. **API:** Crear endpoints protegidos para operaciones
6. **Notificaciones:** Alertas para cambios importantes

