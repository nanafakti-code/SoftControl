# SoftControl - Mini CRM Astro

Un sistema de gestión de clientes (CRM) moderno construido con **Astro**, **Supabase** y **Stripe**, diseñado para empresas que necesitan gestionar clientes, productos, licencias y suscripciones de forma sencilla y eficiente.

## 🚀 Características Principales

### 👥 Gestión de Usuarios y Roles
- Sistema de autenticación con **Supabase Auth**
- Roles diferenciados: Superadmin, Admin, Usuario
- Control de acceso basado en RLS (Row Level Security)
- Gestión de perfiles de usuario con foto y datos personalizados

### 💼 Gestión Empresarial
- Panel de control administrativo completo
- Vista detallada de empresas/clientes
- Seguimiento de suscripciones activas
- Gestión de licencias (activa, inactiva, expirada, suspendida)
- Inventario de productos

### 💳 Pagos e Integraciones
- Integración con **Stripe** para pagos (modo test)
- Sistema de suscripciones con diferentes planes
- Webhooks para actualizar estado de suscripciones
- Cancelación de suscripciones con reembolsos

### 📧 Comunicaciones Automatizadas
- Envío de emails con **Gmail SMTP** y **Brevo**
- Notificaciones de creación de cuenta
- Recordatorios de suscripción
- Confirmaciones de transacciones
- Sistema de test de emails integrado

### 📊 Dashboard Inteligente
- Visualización de datos de ventas por empresa
- Estadísticas de suscripciones
- Listado de licencias con estados
- Gestión de clientes y productos

---

## 🛠️ Stack Tecnológico

| Tecnología | Propósito |
|-----------|----------|
| **Astro 4.16** | Framework web estático con SSR |
| **TypeScript** | Tipado estático para JavaScript |
| **Supabase** | Base de datos PostgreSQL + Auth |
| **Stripe** | Procesamiento de pagos |
| **Tailwind CSS** | Estilos con utilidades CSS |
| **Node.js** | Runtime para scripts del servidor |
| **Gmail/Brevo** | Servicio de emails |

---

## 📋 Requisitos Previos

- **Node.js** >= 18.x
- **npm** o **yarn**
- Cuenta en **Supabase** (https://supabase.com)
- Cuenta en **Stripe** (https://stripe.com)
- Cuenta en **Gmail** o **Brevo** (para emails)

---

## ⚙️ Instalación

### 1. Clonar el Repositorio
```bash
git clone https://github.com/nanafakti-code/SoftControl.git
cd SoftControl
```

### 2. Instalar Dependencias
```bash
npm install
```

### 3. Configurar Variables de Entorno

Crea un archivo `.env.local` en la raíz del proyecto:

```env
# SUPABASE
PUBLIC_SUPABASE_URL=https://tu-proyecto.supabase.co
PUBLIC_SUPABASE_ANON_KEY=tu-clave-anonima
SUPABASE_SERVICE_ROLE_KEY=tu-service-role-key

# STRIPE
STRIPE_SECRET_KEY=sk_test_xxxxx
PUBLIC_STRIPE_PUBLIC_KEY=pk_test_xxxxx
STRIPE_WEBHOOK_SECRET=whsec_xxxxx

# EMAIL (Elige uno)
# Gmail
GMAIL_USER=tu-email@gmail.com
GMAIL_PASSWORD=tu-contraseña-app

# O Brevo
BREVO_API_KEY=tu-api-key

# GENERAL
SITE_URL=http://localhost:3000
```

> ⚠️ **Nota**: Consulta [01_GUIA_INSTALACION_PASO_A_PASO.md](01_GUIA_INSTALACION_PASO_A_PASO.md) para instrucciones detalladas sobre cómo obtener estas credenciales.

### 4. Configurar Base de Datos

Ejecuta los scripts SQL en orden en tu consola de Supabase:

1. **Estructura base**: `database_migration.sql`
2. **Usuarios y roles**: `USUARIOS_ROLES_MIGRACION.sql`
3. **Sistema de RLS**: `FIX_RLS_FOR_ADMIN_ACCESS.sql` y `FIX_RLS_DELETE_POLICIES.sql`
4. **Otros (si es necesario)**: Archivos `.sql` según tu configuración

---

## 🏃 Uso

### Iniciar Servidor de Desarrollo
```bash
npm run dev
```

El servidor estará disponible en `http://localhost:3000`

### Compilar para Producción
```bash
npm run build
```

### Vista Previa de Producción
```bash
npm run preview
```

---

## 📁 Estructura del Proyecto

```
SoftControl/
├── src/
│   ├── components/          # Componentes Astro reutilizables
│   │   ├── Navbar.astro
│   │   ├── DeleteConfirmModal.astro
│   │   └── ...
│   ├── layouts/             # Layouts base (DashboardLayout, etc)
│   ├── lib/                 # Utilidades y servicios
│   │   ├── supabase.ts     # Cliente Supabase + funciones de BD
│   │   ├── email.ts        # Configuración de emails
│   │   ├── brevo.ts        # Integración Brevo
│   │   └── ...
│   ├── pages/              # Rutas/páginas de la aplicación
│   │   ├── index.astro             # Landing page
│   │   ├── login.astro             # Inicio de sesión
│   │   ├── dashboard.astro         # Dashboard usuario
│   │   ├── pricing.astro           # Página de precios
│   │   ├── admin/                  # Área administrativa
│   │   │   ├── dashboard.astro     # Dashboard admin
│   │   │   ├── users.astro         # Gestión de usuarios
│   │   │   └── company/[id].astro  # Detalles de empresa
│   │   ├── clients/        # Gestión de clientes
│   │   ├── products/       # Gestión de productos
│   │   ├── licenses/       # Gestión de licencias
│   │   ├── subscriptions/  # Gestión de suscripciones
│   │   └── api/            # Endpoints API
│   │       ├── stripe/     # Webhooks y pagos Stripe
│   │       ├── email/      # Envío de emails
│   │       └── ...
│   └── styles/             # Estilos globales
├── .env.local              # Variables de entorno (local)
├── astro.config.mjs        # Configuración de Astro
├── tailwind.config.js      # Configuración de Tailwind
├── tsconfig.json           # Configuración de TypeScript
└── package.json            # Dependencias del proyecto
```

---

## 🔐 Sistema de Autenticación y Roles

El proyecto implementa un sistema de roles robusto basado en RLS de Supabase:

### Roles Disponibles
| Rol | Permisos |
|-----|----------|
| **superadmin** | Acceso total, gestión de usuarios y roles |
| **admin** | Gestión de clientes, productos, licencias |
| **user** | Acceso limitado a sus propios datos |

### Políticas de Seguridad (RLS)
- Los usuarios solo pueden ver sus propios datos por defecto
- Los admins pueden ver datos de sus clientes
- Los superadmins tienen acceso total
- Las operaciones de escritura requieren permisos específicos

Consulta [SISTEMA_ROLES_PERMISOS.md](SISTEMA_ROLES_PERMISOS.md) para más detalles.

---

## 💳 Integración con Stripe

El sistema soporta:
- ✅ Creación de sesiones de pago
- ✅ Webhooks para actualizar suscripciones
- ✅ Cancelación de suscripciones
- ✅ Modo test para desarrollo

**Configuración en Stripe:**
1. Obtén tus claves en el [Dashboard de Stripe](https://dashboard.stripe.com)
2. Configura el webhook en `https://tu-dominio/api/stripe/webhook`
3. Actualiza las variables de entorno

Consulta [INTEGRACION_STRIPE_COMPLETA.md](INTEGRACION_STRIPE_COMPLETA.md) para guía completa.

---

## 📧 Sistema de Emails

El proyecto soporta múltiples proveedores:

### Opción 1: Gmail (Recomendado para desarrollo)
```env
GMAIL_USER=tu-email@gmail.com
GMAIL_PASSWORD=tu-app-password  # No tu contraseña normal
```

### Opción 2: Brevo
```env
BREVO_API_KEY=tu-api-key
```

**Eventos que generan emails:**
- Creación de cuenta
- Confirmación de suscripción
- Recordatorios de vencimiento
- Notificaciones de licencia

Consulta [EMAIL_SYSTEM.md](EMAIL_SYSTEM.md) para configuración detallada.

---

## 🗄️ Base de Datos

### Tablas Principales
- **profiles** - Datos de usuarios
- **user_subscriptions** - Suscripciones activas
- **subscription_plans** - Planes disponibles
- **products** - Productos/servicios
- **licenses** - Licencias de productos
- **clients** - Clientes de usuarios

### Ejecutar Migraciones
```bash
# Desde la consola SQL de Supabase, ejecuta en orden:
1. database_migration.sql
2. USUARIOS_ROLES_MIGRACION.sql
3. FIX_RLS_FOR_ADMIN_ACCESS.sql
```

---

## 🧪 Testing

### Test de Emails
```bash
# Visita la página de test de emails
curl http://localhost:3000/api/email/test
```

### Datos de Prueba Stripe
- **Tarjeta válida**: `4242 4242 4242 4242`
- **Tarjeta rechazada**: `4000 0000 0000 0002`
- **Cualquier fecha futura y CVC**: `123`

---

## 📚 Documentación Adicional

El proyecto incluye documentación detallada en la raíz:

- 📖 [01_GUIA_INSTALACION_PASO_A_PASO.md](01_GUIA_INSTALACION_PASO_A_PASO.md) - Instalación paso a paso
- 🔐 [SISTEMA_ROLES_PERMISOS.md](SISTEMA_ROLES_PERMISOS.md) - Sistema de roles explicado
- 💳 [INTEGRACION_STRIPE_COMPLETA.md](INTEGRACION_STRIPE_COMPLETA.md) - Stripe setup
- 📧 [EMAIL_SYSTEM.md](EMAIL_SYSTEM.md) - Configuración de emails
- 🎯 [ARQUITECTURA_COMPLETA.md](ARQUITECTURA_COMPLETA.md) - Arquitectura del proyecto
- 📋 [GUIA_SUSCRIPCIONES.md](GUIA_SUSCRIPCIONES.md) - Sistema de suscripciones
- 🚀 [QUICK_START_5MINUTOS.md](QUICK_START_5MINUTOS.md) - Inicio rápido

---

## 🐛 Troubleshooting

### Error: "No puedo conectar a Supabase"
- Verifica que `PUBLIC_SUPABASE_URL` y `PUBLIC_SUPABASE_ANON_KEY` son correctas
- Comprueba que tu IP está whitelistada en Supabase

### Error: "PGRST116" en dashboard
- Asegúrate de haber ejecutado `FIX_RLS_FOR_ADMIN_ACCESS.sql`
- Verifica que tu usuario tiene el rol correcto en la tabla `profiles`

### Los emails no se envían
- Comprueba las variables de entorno (GMAIL_USER, GMAIL_PASSWORD o BREVO_API_KEY)
- Para Gmail, usa una [contraseña de aplicación](https://myaccount.google.com/apppasswords), no tu contraseña normal
- Revisa los logs en la consola

### Stripe webhook no funciona
- Asegúrate de que el endpoint es accesible desde internet
- Verifica que `STRIPE_WEBHOOK_SECRET` es correcto
- Prueba con `stripe listen` en desarrollo

---

## 🤝 Contribuir

Si encuentras bugs o tienes mejoras, por favor:

1. Fork el repositorio
2. Crea una rama (`git checkout -b feature/mejora`)
3. Commit cambios (`git commit -am 'Añade mejora'`)
4. Push a la rama (`git push origin feature/mejora`)
5. Abre un Pull Request

---

## 📄 Licencia

Este proyecto es propietario. Todos los derechos reservados.

---

## 📞 Soporte

Para soporte o preguntas, contacta a través de:
- 📧 Email: soporte@softcontrol.app
- 🐛 Issues: Abre un issue en GitHub

---

## 🙏 Agradecimientos

- **Astro Team** - Framework increíble
- **Supabase** - Base de datos y autenticación
- **Stripe** - Procesamiento de pagos
- **Tailwind CSS** - Estilos y utilities

---

## 📝 Notas de Desarrollo

### Variables de Entorno Clave
```env
# Development
NODE_ENV=development
SITE_URL=http://localhost:3000

# Production
NODE_ENV=production
SITE_URL=https://tu-dominio.com
```

### Scripts Útiles
```bash
npm run dev       # Iniciar servidor de desarrollo
npm run build     # Compilar para producción
npm run preview   # Vista previa de producción
npm run format    # Formatear código
npm run lint      # Verificar código
```

### Próximas Mejoras Planeadas
- [ ] App móvil Flutter
- [ ] Reportes avanzados
- [ ] Integración con más pasarelas de pago
- [ ] Analytics mejorado
- [ ] Integración con CRM externos

---

**Versión**: 1.0.0  
**Última actualización**: Diciembre 2025  
**Mantener por**: Equipo de Desarrollo SoftControl
