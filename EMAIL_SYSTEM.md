# Sistema de Envío de Correos - SoftControl CRM

## Configuración

La aplicación utiliza **Resend** como servicio de envío de correos. La API key se debe configurar en el archivo `.env`:

```env
RESEND_API_KEY=re_eQHDeLWE_7F5VsyYrpc2zQ6qhZkVozzjF
```

## Funcionalidades Implementadas

### 1. Correo de Bienvenida (Welcome Email)
**Cuándo se envía**: Cuando se crea un nuevo cliente
**Función**: `sendClientWelcomeEmail(clientEmail, clientName)`

```typescript
await sendClientWelcomeEmail("cliente@example.com", "Juan García");
```

**Contenido**: 
- Mensaje de bienvenida al CRM
- Información sobre gestión de productos y licencias

### 2. Correo de Licencia Próxima a Vencer
**Función**: `sendLicenseExpiringEmail(clientEmail, clientName, licenseId, expirationDate)`

```typescript
await sendLicenseExpiringEmail(
    "cliente@example.com",
    "Juan García",
    "LIC-001",
    "2025-12-31"
);
```

**Contenido**:
- Alerta sobre licencia próxima a vencer
- Fecha de expiración
- Instrucciones para renovar

### 3. Correo de Nuevo Producto
**Función**: `sendProductCreatedEmail(clientEmail, clientName, productName, productId)`

```typescript
await sendProductCreatedEmail(
    "cliente@example.com",
    "Juan García",
    "SoftControl Suite",
    "PROD-001"
);
```

**Contenido**:
- Confirmación de producto registrado
- Detalles del producto
- Información sobre asignación de licencias

## Endpoint API

### POST `/api/email/send`

Envía cualquier tipo de correo desde la API.

**Parámetros base**:
- `type` (string): Tipo de correo (`welcome`, `license-expiring`, `product-created`)
- `email` (string): Email del destinatario
- `name` (string): Nombre del cliente

**Ejemplo - Bienvenida**:
```json
{
    "type": "welcome",
    "email": "cliente@example.com",
    "name": "Juan García"
}
```

**Ejemplo - Licencia próxima a vencer**:
```json
{
    "type": "license-expiring",
    "email": "cliente@example.com",
    "name": "Juan García",
    "licenseId": "LIC-001",
    "expirationDate": "2025-12-31"
}
```

**Ejemplo - Producto creado**:
```json
{
    "type": "product-created",
    "email": "cliente@example.com",
    "name": "Juan García",
    "productId": "PROD-001",
    "productName": "SoftControl Suite"
}
```

## Uso en Componentes

### Importar funciones
```typescript
import { 
    sendClientWelcomeEmail, 
    sendLicenseExpiringEmail, 
    sendProductCreatedEmail 
} from "../../lib/email";
```

### Usar en formularios POST
```typescript
if (Astro.request.method === "POST") {
    try {
        // ... lógica del formulario ...
        
        // Enviar correo
        await sendClientWelcomeEmail(email, name);
        
        // Redirigir o mostrar éxito
        return Astro.redirect("/success");
    } catch (error) {
        console.error("Error:", error);
    }
}
```

## Manejo de Errores

Los errores en el envío de correos se registran en la consola pero no interrumpen el flujo de la aplicación. Si el correo falla, el usuario seguirá viendo el éxito de su acción principal.

```typescript
try {
    await sendClientWelcomeEmail(email, name);
} catch (emailError) {
    console.error("Error al enviar correo:", emailError);
    // El flujo principal continúa
}
```

## Plantillas de Correos

Las plantillas HTML personalizadas se encuentran en `src/lib/email.ts`. Puedes editarlas para cambiar:
- Colores y branding
- Contenido del mensaje
- Estructura HTML

## Próximas Mejoras

- [ ] Agregar más tipos de correos (renovación completada, licencia expirada, cambios en productos)
- [ ] Sistema de cola para envíos en background
- [ ] Dashboard de historial de correos enviados
- [ ] Customización de plantillas en la UI
- [ ] Envío automático de recordatorios de vencimiento
