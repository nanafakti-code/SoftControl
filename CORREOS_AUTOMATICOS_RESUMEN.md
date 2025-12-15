# 📧 Sistema Automático de Correos - Resumen Completo

## Estado: ✅ IMPLEMENTADO

### Configuración Base
- **Proveedor**: Brevo SMTP
- **Correo**: softcontrolcrm@gmail.com
- **Clave API**: zqov eira ojyh kaft
- **Archivo de configuración**: `.env.local`

---

## 🎯 Eventos que Envían Correos

### 1️⃣ Creación de Usuario por Superadmin
**Archivo**: `src/pages/admin/users.astro`
**Trigger**: Cuando el superadmin crea un usuario
**Correo enviado a**: Email del usuario creado
**Contenido**:
- ✅ Bienvenida a SoftControl CRM
- ✅ Credenciales de acceso (email y contraseña temporal)
- ✅ Advertencia sobre cambiar contraseña
- ✅ Link al login

**Función**: `sendUserWelcomeEmail(userEmail, userName, tempPassword)`

---

### 2️⃣ Adquisición de Plan de Suscripción
**Archivo**: `src/pages/api/stripe/webhook.ts`
**Trigger**: Evento `checkout.session.completed` de Stripe
**Correo enviado a**: Email del usuario que adquirió el plan
**Contenido**:
- ✅ Confirmación de suscripción
- ✅ Nombre del plan adquirido
- ✅ Precio y ciclo de facturación
- ✅ Link a gestionar suscripción

**Función**: `sendSubscriptionConfirmationEmail(userEmail, userName, planName, price, billingCycle)`

---

### 3️⃣ Cancelación de Suscripción
**Archivo**: `src/pages/api/stripe/webhook.ts`
**Trigger**: Evento `customer.subscription.deleted` de Stripe
**Correo enviado a**: Email del usuario que canceló
**Contenido**:
- ✅ Confirmación de cancelación
- ✅ Nombre del plan cancelado
- ✅ Fecha de cancelación
- ✅ Información de nuevo plan (Free)
- ✅ Link a ver otros planes

**Función**: `sendSubscriptionCancelledEmail(userEmail, userName, planName)`

---

### 4️⃣ Adquisición de Licencia
**Archivo**: `src/pages/licenses/create.astro`
**Trigger**: Cuando se crea una nueva licencia
**Correo enviado a**: Email del cliente que adquirió la licencia
**Contenido**:
- ✅ Confirmación de licencia
- ✅ Producto asociado
- ✅ Tipo de licencia (Única / Suscripción)
- ✅ Clave de licencia completa
- ✅ Instrucción de guardar en lugar seguro

**Función**: `sendLicensePurchaseConfirmationEmail(clientEmail, clientName, productName, licenseKey, licenseType)`

---

## 📊 Resumen de Integraciones

| Evento | Archivo | Función | Destinatario |
|--------|---------|---------|-------------|
| Crear Usuario | admin/users.astro | sendUserWelcomeEmail | Email del usuario |
| Adquirir Plan | api/stripe/webhook.ts | sendSubscriptionConfirmationEmail | Email del usuario |
| Cancelar Plan | api/stripe/webhook.ts | sendSubscriptionCancelledEmail | Email del usuario |
| Crear Licencia | licenses/create.astro | sendLicensePurchaseConfirmationEmail | Email del cliente |

---

## 🔄 Flujos de Envío

### Flujo 1: Crear Usuario
```
SuperAdmin llena formulario en /admin/users
    ↓
Se crea usuario en Supabase Auth
    ↓
Se crea perfil en tabla profiles
    ↓
✉️ Sistema envía correo de bienvenida con credenciales
    ↓
Usuario recibe correo con email y contraseña temporal
```

### Flujo 2: Adquirir Suscripción
```
Usuario selecciona plan en /pricing
    ↓
Redirige a checkout de Stripe
    ↓
Pago procesado por Stripe
    ↓
Webhook recibe evento checkout.session.completed
    ↓
Se crea suscripción en BD
    ↓
✉️ Sistema envía correo de confirmación con detalles
    ↓
Usuario recibe confirmación de suscripción activa
```

### Flujo 3: Cancelar Suscripción
```
Usuario hace clic en "Cancelar Suscripción" en /subscriptions/manage
    ↓
Modal solicita confirmación
    ↓
Cancela en Stripe
    ↓
Webhook recibe evento customer.subscription.deleted
    ↓
Busca suscripción en BD
    ↓
✉️ Sistema envía correo de cancelación
    ↓
Usuario recibe confirmación de cancelación
```

### Flujo 4: Crear Licencia
```
Admin/Staff crea licencia en /licenses/create
    ↓
Se completa formulario con cliente y producto
    ↓
Se guarda licencia en BD
    ↓
Se genera clave de licencia única
    ↓
✉️ Sistema envía correo de confirmación al cliente
    ↓
Cliente recibe correo con su clave de licencia
```

---

## 🛠️ Funciones Disponibles en `src/lib/email.ts`

```typescript
// Correos de usuarios
sendUserWelcomeEmail(userEmail, userName, tempPassword)
sendSubscriptionConfirmationEmail(userEmail, userName, planName, price, billingCycle)
sendSubscriptionCancelledEmail(userEmail, userName, planName)

// Correos de clientes
sendLicensePurchaseConfirmationEmail(clientEmail, clientName, productName, licenseKey, licenseType)

// Correos existentes (conservados)
sendClientWelcomeEmail()
sendLicenseExpiringEmail()
sendProductCreatedEmail()
sendLicensePurchaseEmail()
sendLicenseSaleNotificationEmail()
sendLicenseUpdateEmailToClient()
sendLicenseUpdateEmailToAdmin()
sendProductUpdateEmailToAdmin()
sendClientUpdateEmailToAdmin()
```

---

## ✅ Manejo de Errores

Todos los correos implementan manejo de errores robusto:

```typescript
try {
    await sendEmail(...);
    console.log(`✅ Correo enviado exitosamente`);
} catch (emailError) {
    console.error(`⚠️ Error al enviar correo: ${emailError}`);
    // No interrumpimos el flujo principal
}
```

**Característica**: Los errores en correos NO interrumpen las operaciones principales:
- Si falla el envío de correo de bienvenida, el usuario sigue siendo creado
- Si falla el correo de suscripción, la suscripción sigue siendo válida
- Si falla el correo de licencia, la licencia sigue siendo válida

---

## 📝 Logs y Debugging

Todos los eventos generan logs en la consola del servidor:

```
✅ Correo de bienvenida enviado a usuario@example.com
📧 Correo de confirmación de suscripción enviado a usuario@example.com
📧 Correo de licencia enviado a cliente@example.com
⚠️ Error al enviar correo: ...
```

---

## 🧪 Pruebas

### Endpoint de Prueba
- **URL**: POST `/api/email/test`
- **Respuesta**: Envía correo de prueba a softcontrolcrm@gmail.com

### Curl
```bash
curl -X POST http://localhost:4321/api/email/test
```

---

## 📦 Dependencias Utilizadas

- **nodemailer**: Para conexión SMTP
- **Brevo**: Servidor SMTP de correos
- **Stripe**: Webhooks para eventos de suscripción

---

## ⚠️ Notas Importantes

1. **Verificar remitente**: Asegúrate de verificar softcontrolcrm@gmail.com en Brevo
2. **SMTP habilitado**: Tu plan de Brevo debe tener SMTP habilitado
3. **Credenciales seguras**: Nunca compartir `.env.local`
4. **Límites de Brevo**: Verifica los límites de correos de tu plan
5. **URLs localhost**: En producción cambiar `localhost:4321` a tu dominio real

---

## 🚀 Próximas Mejoras (Opcionales)

- [ ] Plantillas HTML mejoradas con más personalización
- [ ] Variables de plantilla dinámicas
- [ ] Unsubscribe automático en correos
- [ ] Historial de correos enviados
- [ ] Retry automático para correos fallidos
- [ ] Tracking de aperturas y clics
- [ ] Cola de correos para masivos

---

**Fecha de implementación**: 14 de diciembre de 2025
**Estado**: ✅ LISTO PARA PRODUCCIÓN
