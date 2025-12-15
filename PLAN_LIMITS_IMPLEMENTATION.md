# Implementación de Límites de Planes de Suscripción

## 📋 Resumen

Se ha implementado un sistema completo de validación de límites de recursos basados en el plan de suscripción del usuario. Los usuarios no pueden exceder los límites de su plan y reciben un mensaje claro indicándoles que necesitan actualizar su plan.

## 🎯 Límites por Plan

### Plan Gratuito
- **Máximo 5 clientes**
- **Máximo 2 productos**
- **Máximo 5 licencias**
- **Precio:** €0.00/mes

### Plan Básico
- **Máximo 10 clientes**
- **Máximo 5 productos**
- **Máximo 10 licencias**
- **Precio:** €9.99/mes

### Plan Profesional
- **Máximo 50 clientes**
- **Máximo 25 productos**
- **Máximo 50 licencias**
- **Precio:** €29.99/mes

### Plan Enterprise
- **Ilimitado en todo**
- **Precio:** €99.99/mes

## 📝 Cambios Realizados

### 1. Base de Datos (`subscription_migration.sql`)
- ✅ Añadido **Plan Gratuito** con los límites especificados (5 clientes, 2 productos, 5 licencias)
- Los 4 planes (Gratuito, Básico, Profesional, Enterprise) se insertan automáticamente al ejecutar la migración

### 2. Validación de Clientes (`src/pages/clients/create.astro`)
- ✅ Ya implementado - El sistema valida el límite de clientes
- Muestra un banner de alerta si se alcanza el límite
- Ofrece botón directo para actualizar el plan

### 3. Validación de Productos (`src/pages/products/create.astro`)
- ✅ Implementado validación de límites de productos
- Verifica antes de mostrar el formulario
- Verifica nuevamente antes de crear el producto
- Muestra banner con plan actual y límites alcanzados
- Oculta el formulario cuando se alcanza el límite

### 4. Validación de Licencias (`src/pages/licenses/create.astro`)
- ✅ Implementado validación de límites de licencias
- Valida las licencias **activas** contra el límite del plan
- Verifica antes de mostrar el formulario
- Verifica nuevamente antes de crear la licencia
- Muestra banner con plan actual y límites alcanzados
- Oculta el formulario cuando se alcanza el límite

## 🔧 Funciones Utilizadas

Todas las validaciones utilizan funciones ya existentes en `src/lib/supabase.ts`:

- `getUser()` - Obtiene el usuario autenticado
- `getUserSubscription(userId)` - Obtiene la suscripción activa del usuario
- `getSubscriptionLimits(userId)` - Devuelve los límites del plan actual
- `getStatistics()` - Obtiene el total de clientes, productos y licencias
- `getLicenses(statusFilter)` - Obtiene licencias filtradas por estado

## 💬 Mensajes de Usuario

Cuando un usuario intenta exceder sus límites, ve:

1. **Mensaje de error en rojo** si intenta enviar el formulario
2. **Banner de alerta en naranja** con:
   - Nombre del plan actual
   - Límite permitido
   - Cantidad actual usada
   - Botón directo para actualizar el plan

**Ejemplo:**
```
⚠️ Límite de productos alcanzado

Tu plan Gratuito te permite crear hasta 2 productos.
Ya tienes 2 de 2.

[Actualizar Plan]
```

## 🚀 Flujo de Validación

### Para Productos y Licencias:

1. **Al cargar la página:** Se verifica el límite y se oculta el formulario si está alcanzado
2. **Si el usuario intenta acceder directamente:** Se valida nuevamente
3. **Mensaje claro:** Se indica el plan, límite y uso actual
4. **Enlace directo:** Botón para ir a la página de precios y actualizar

## ✅ Pruebas Recomendadas

1. Crear un usuario sin suscripción (plan gratuito por defecto)
2. Crear 5 clientes (límite gratuito)
3. Intentar crear el 6to cliente - debe aparecer el banner
4. Crear 2 productos (límite gratuito)
5. Intentar crear el 3er producto - debe aparecer el banner
6. Crear 5 licencias activas (límite gratuito)
7. Intentar crear la 6ta licencia - debe aparecer el banner
8. Suscribirse a un plan superior y verificar que los límites se actualizan

## 📊 Base de Datos

Los límites se almacenan en la tabla `subscription_plans`:

```
┌─────────────────────────────────────────────────────────┐
│ subscription_plans                                       │
├─────────────────────────────────────────────────────────┤
│ id              | UUID (Primary Key)                    │
│ name            | 'gratuito', 'basico', etc.           │
│ display_name    | 'Plan Gratuito', 'Plan Básico', etc. │
│ max_clients     | 5, 10, 50, 999999                    │
│ max_products    | 2, 5, 25, 999999                     │
│ max_licenses    | 5, 10, 50, 999999                    │
│ ...             | Otros campos                         │
└─────────────────────────────────────────────────────────┘
```

Los usuarios obtienen sus límites desde `user_subscriptions` que referencia a `subscription_plans`.

## 🔐 Seguridad

- Las validaciones se hacen **servidor-side** antes de crear registros
- Se valida dos veces: al cargar y al enviar el formulario (previene race conditions)
- Las funciones usan Supabase RLS para garantizar que cada usuario solo vea sus propios datos
- No es posible circunvalar los límites por el lado del cliente

