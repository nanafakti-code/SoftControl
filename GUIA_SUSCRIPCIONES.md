# Guía de Configuración - Sistema de Suscripciones

## 📋 Descripción General

SoftControl ahora incluye un **sistema completo de suscripciones** que permite a los usuarios elegir entre diferentes planes de pago. El sistema está completamente funcional en modo **demo/simulado**, lo que significa que no necesitas configurar Stripe ni ningún servicio externo para probarlo.

## 🎯 Características Implementadas

✅ **3 Planes de Suscripción**:
- **Plan Básico** (€9.99/mes): 10 clientes, 5 productos, 10 licencias
- **Plan Profesional** (€29.99/mes): 50 clientes, 25 productos, 50 licencias
- **Plan Enterprise** (€99.99/mes): Ilimitado

✅ **Páginas Implementadas**:
- `/pricing` - Página de planes y precios
- `/subscriptions/manage` - Gestión de suscripción
- `/subscriptions/success` - Confirmación de suscripción

✅ **Funcionalidades**:
- Suscripción a planes
- Cancelación de suscripción
- Cambio de plan
- Widget en dashboard mostrando plan actual
- Límites según el plan (preparado para implementar)

## 🚀 Cómo Usar el Sistema

### 1. Ejecutar la Migración de Base de Datos

Primero, necesitas crear las tablas de suscripciones en Supabase:

1. Abre tu proyecto en [Supabase](https://supabase.com)
2. Ve a **SQL Editor**
3. Abre el archivo `subscription_migration.sql` del proyecto
4. Copia todo el contenido y pégalo en el editor SQL
5. Haz clic en **Run** para ejecutar el script

Esto creará:
- Tabla `subscription_plans` con 3 planes predefinidos
- Tabla `user_subscriptions` para las suscripciones de usuarios
- Políticas RLS para seguridad
- Índices para rendimiento

### 2. Navegar a la Página de Precios

Una vez ejecutada la migración:

1. Inicia tu aplicación: `npm run dev`
2. Inicia sesión en SoftControl
3. Haz clic en **"Planes"** en el menú de navegación
4. Verás los 3 planes disponibles con sus características

### 3. Suscribirse a un Plan

1. En la página de precios, haz clic en **"Suscribirse Ahora"** en cualquier plan
2. La suscripción se activará inmediatamente (modo demo)
3. Serás redirigido a la página de confirmación
4. Verás tu nuevo plan activo en el dashboard

### 4. Gestionar tu Suscripción

Desde el dashboard:
- Verás un widget con tu plan actual
- Haz clic en **"Gestionar"** para ver detalles
- Puedes cambiar de plan o cancelar tu suscripción

## 📁 Estructura de Archivos Creados

```
mini-crm/
├── subscription_migration.sql          # Script SQL de migración
├── src/
│   ├── components/
│   │   └── PricingCard.astro          # Componente de tarjeta de precio
│   ├── pages/
│   │   ├── pricing.astro              # Página de planes
│   │   ├── subscriptions/
│   │   │   ├── manage.astro           # Gestión de suscripción
│   │   │   └── success.astro          # Confirmación de suscripción
│   │   ├── api/
│   │   │   └── subscriptions/
│   │   │       ├── subscribe.ts       # API para suscribirse
│   │   │       └── cancel.ts          # API para cancelar
│   └── lib/
│       └── supabase.ts                # Funciones de suscripción añadidas
```

## 🎨 Diseño y Estética

El sistema mantiene completamente el diseño de SoftControl:

- ✅ **Gradientes por plan**: Azul (Básico), Verde (Profesional), Morado (Enterprise)
- ✅ **Modo oscuro**: Totalmente compatible
- ✅ **Animaciones**: Efectos hover, transiciones suaves
- ✅ **Responsive**: Funciona en móvil, tablet y escritorio
- ✅ **Iconos personalizados**: Cada plan tiene su propio icono

## 🔧 Cómo Funciona (Modo Demo)

En el modo actual (sin Stripe):

1. **Suscripción**: Al hacer clic en "Suscribirse", se crea directamente un registro en `user_subscriptions`
2. **Sin pagos reales**: No se procesa ningún pago (es una simulación)
3. **Gestión completa**: Puedes cambiar y cancelar planes libremente
4. **Límites**: Los límites están definidos pero no se aplican automáticamente (puedes implementarlos según necesites)

## 🔄 Migrar a Stripe Real (Futuro)

Si en el futuro quieres conectar Stripe real:

1. Crear cuenta en [Stripe](https://stripe.com)
2. Crear productos y precios en Stripe Dashboard
3. Modificar `/api/subscriptions/subscribe.ts` para crear sesión de Stripe Checkout
4. Configurar webhooks de Stripe
5. Añadir variables de entorno:
   ```
   STRIPE_SECRET_KEY=sk_...
   PUBLIC_STRIPE_PUBLISHABLE_KEY=pk_...
   STRIPE_WEBHOOK_SECRET=whsec_...
   ```

## 📊 Tablas de Base de Datos

### subscription_plans

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | UUID | ID único del plan |
| name | TEXT | Nombre interno (basico, profesional, enterprise) |
| display_name | TEXT | Nombre mostrado al usuario |
| description | TEXT | Descripción del plan |
| price_monthly | DECIMAL | Precio mensual en euros |
| features | JSONB | Array de características |
| max_clients | INTEGER | Límite de clientes |
| max_products | INTEGER | Límite de productos |
| max_licenses | INTEGER | Límite de licencias |
| is_active | BOOLEAN | Si el plan está activo |

### user_subscriptions

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | UUID | ID único de la suscripción |
| user_id | UUID | ID del usuario (FK a profiles) |
| plan_id | UUID | ID del plan (FK a subscription_plans) |
| status | TEXT | Estado: active, cancelled, expired, trial |
| started_at | TIMESTAMP | Fecha de inicio |
| expires_at | TIMESTAMP | Fecha de expiración (opcional) |
| cancelled_at | TIMESTAMP | Fecha de cancelación (opcional) |

## 🎯 Próximos Pasos Sugeridos

1. **Implementar límites**: Añadir validación en las páginas de creación (clientes, productos, licencias) para respetar los límites del plan
2. **Notificaciones**: Enviar emails cuando se suscriba o cancele
3. **Reportes**: Añadir estadísticas de suscripciones en el dashboard de admin
4. **Pruebas**: Probar todos los flujos (suscribirse, cambiar, cancelar)

## ❓ Preguntas Frecuentes

**¿Necesito Stripe para usar esto?**
No, el sistema funciona completamente sin Stripe en modo demo.

**¿Los pagos son reales?**
No, es una simulación. No se procesa ningún pago real.

**¿Puedo cambiar los precios?**
Sí, edita los valores en `subscription_migration.sql` antes de ejecutar la migración, o actualiza directamente en Supabase.

**¿Cómo añado más planes?**
Añade más INSERT statements en `subscription_migration.sql` con los datos del nuevo plan.

**¿Los límites se aplican automáticamente?**
No, están definidos en la base de datos pero necesitas implementar la validación en tu código.

## 🐛 Solución de Problemas

**Error: "No se pueden cargar los planes"**
- Verifica que ejecutaste `subscription_migration.sql` en Supabase
- Comprueba que las tablas `subscription_plans` y `user_subscriptions` existen

**No veo el widget de suscripción en el dashboard**
- Asegúrate de haber iniciado sesión
- Verifica que no hay errores en la consola del navegador

**Error al suscribirme**
- Comprueba que el usuario está autenticado
- Verifica que las políticas RLS están configuradas correctamente

## 📞 Soporte

Si encuentras algún problema:
1. Revisa la consola del navegador para errores
2. Verifica los logs del servidor
3. Comprueba que las tablas existen en Supabase
4. Asegúrate de que las políticas RLS están activas

---

**¡Listo!** Tu sistema de suscripciones está completamente funcional. Disfruta probando los diferentes planes y personalizando el sistema según tus necesidades. 🚀
