# Configuración de Stripe

## Pasos para configurar Stripe

### 1. Crear cuenta en Stripe
- Ve a https://stripe.com y crea una cuenta
- Accede al dashboard

### 2. Obtener claves de Stripe
En el dashboard de Stripe:
1. Ve a **Settings** → **API keys**
2. Copia las siguientes claves en el modo que necesites (Test o Live)

**Claves necesarias:**
- `Publishable key` (PUBLIC) - Segura para usar en frontend
- `Secret key` (PRIVADA) - NUNCA compartir, solo para backend

### 3. Configurar variables de ambiente

Copia el contenido de `.env.example` a `.env.local` y completa:

```env
# Stripe Configuration
PUBLIC_STRIPE_PUBLIC_KEY=pk_test_XXX...  # Tu Publishable Key
STRIPE_SECRET_KEY=sk_test_XXX...         # Tu Secret Key
STRIPE_WEBHOOK_SECRET=whsec_XXX...       # Tu Webhook Secret
```

### 4. Configurar Webhook en Stripe

Para que el webhook funcione:

1. En Stripe Dashboard → **Developers** → **Webhooks**
2. Haz clic en **Add endpoint**
3. URL del endpoint: `https://tu-dominio.com/api/stripe/webhook`
4. Selecciona eventos:
   - `checkout.session.completed` ✅
   - `customer.subscription.updated` ✅
   - `customer.subscription.deleted` ✅
5. Copia el **Signing secret** en tu `.env.local`

### 5. Probar en local con Stripe CLI

Para testing local:

```bash
# Instalar Stripe CLI
# Desde: https://stripe.com/docs/stripe-cli

# Autenticarte
stripe login

# Escuchar webhooks locales
stripe listen --forward-to localhost:4321/api/stripe/webhook

# Copiar el webhook secret que aparece
# Agregarlo a .env.local como STRIPE_WEBHOOK_SECRET
```

## Variables de Ambiente Necesarias

| Variable | Descripción | Donde obtenerla |
|----------|-------------|-----------------|
| `PUBLIC_STRIPE_PUBLIC_KEY` | Clave pública de Stripe | Stripe Dashboard → API Keys |
| `STRIPE_SECRET_KEY` | Clave secreta de Stripe | Stripe Dashboard → API Keys |
| `STRIPE_WEBHOOK_SECRET` | Secreto del webhook | Stripe Dashboard → Webhooks |

## Flujo de Pago

1. Usuario hace clic en "Suscribirse Ahora"
2. Frontend envía POST a `/api/subscriptions/subscribe`
3. Backend crea sesión de Stripe Checkout
4. Usuario es redirigido a Stripe Checkout
5. Usuario completa el pago
6. Stripe envía evento `checkout.session.completed` al webhook
7. Webhook crea la suscripción en la BD
8. Usuario es redirigido a `/subscriptions/success`

## Testing

### Números de tarjeta de prueba

- **Éxito**: `4242 4242 4242 4242`
- **Fallo**: `4000 0000 0000 0002`
- Fecha: Cualquier fecha futura
- CVC: Cualquier 3 dígitos

## Documentación

- Stripe API: https://stripe.com/docs/api
- Checkout: https://stripe.com/docs/payments/checkout
- Webhooks: https://stripe.com/docs/webhooks
