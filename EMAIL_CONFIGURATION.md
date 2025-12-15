# 📧 Configuración de Sistema de Correos - Brevo SMTP

## Estado: ✅ CONFIGURADO

### Credenciales
- **Correo**: softcontrolcrm@gmail.com
- **API Key**: zqov eira ojyh kaft (almacenada en `.env.local`)
- **Proveedor**: Brevo SMTP (smtp-relay.brevo.com:587)

### Configuración de Archivos

#### 1. `.env.local`
```env
BREVO_SMTP_USER=softcontrolcrm@gmail.com
BREVO_SMTP_PASSWORD=zqov eira ojyh kaft
```

#### 2. `src/lib/brevo.ts`
- Configura la conexión SMTP a Brevo
- Maneja el transporte de correos con Nodemailer
- Usa autenticación con usuario y contraseña

#### 3. `src/lib/email.ts`
- Función genérica `sendEmail()` que orquesta el envío
- Múltiples funciones específicas para diferentes tipos de correos:
  - `sendClientWelcomeEmail()` - Bienvenida de clientes
  - `sendLicenseExpiringEmail()` - Notificación de licencia próxima a vencer
  - `sendProductCreatedEmail()` - Nuevo producto creado
  - `sendLicensePurchaseEmail()` - Compra de licencia
  - `sendLicenseSaleNotificationEmail()` - Notificación de venta
  - `sendLicenseUpdateEmailToClient()` - Actualización de licencia al cliente
  - `sendLicenseUpdateEmailToAdmin()` - Actualización de licencia al admin
  - `sendProductUpdateEmailToAdmin()` - Actualización de producto al admin
  - `sendClientUpdateEmailToAdmin()` - Actualización de cliente al admin

#### 4. `src/pages/api/email/test.ts`
- Endpoint para probar el envío de correos
- **URL**: POST `/api/email/test`
- **Respuesta**: JSON con estado del envío

### Flujo de Envío

```
Usuario realiza acción
    ↓
Sistema llama función específica (ej: sendClientWelcomeEmail)
    ↓
Se construye HTML del correo
    ↓
Se llama sendEmail()
    ↓
sendEmailViaBrevo() se conecta a SMTP de Brevo
    ↓
Correo enviado exitosamente
```

### Pruebas

Para probar que el sistema funciona:

```bash
# En la terminal, hacer request POST a:
curl -X POST http://localhost:4321/api/email/test
```

**Respuesta esperada:**
```json
{
  "success": true,
  "message": "Correo de prueba enviado a través de Brevo",
  "result": { ... }
}
```

### Características

✅ Envío automático de bienvenida al crear clientes
✅ Notificaciones de licencias próximas a vencer
✅ Notificaciones de compra de licencias
✅ Notificaciones de actualizaciones
✅ Manejo de errores sin interrumpir operaciones
✅ Logs detallados en consola
✅ Soporte para múltiples destinatarios

### Próximos Pasos (Opcionales)

- [ ] Implementar plantillas de correo personalizadas por empresa
- [ ] Agregar cola de correos (Bull Queue) para correos masivos
- [ ] Configurar webhook de Brevo para rastrear entregas
- [ ] Implementar templates dinámicos en lugar de HTML inline
- [ ] Agregar retry automático para correos fallidos

### Notas Importantes

⚠️ **IMPORTANTE**: Asegúrate de:
1. Verificar el remitente (softcontrolcrm@gmail.com) en tu cuenta de Brevo
2. Tener el SMTP habilitado en tu plan de Brevo
3. No compartir las credenciales de `.env.local`

---
Configurado: 14 de diciembre de 2025
