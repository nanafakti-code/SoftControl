import type { APIRoute } from 'astro';
import Stripe from 'stripe';
import { createUserSubscription, getProfile, getSubscriptionPlans } from '../../../lib/supabase';
import { sendSubscriptionConfirmationEmail, sendSubscriptionCancelledEmail } from '../../../lib/email';

// Debug: Verificar que las claves se están cargando correctamente
const stripeSecretKey = import.meta.env.STRIPE_SECRET_KEY;
const webhookSecret = import.meta.env.STRIPE_WEBHOOK_SECRET;
console.log(`🔑 Stripe Secret Key loaded: ${stripeSecretKey ? 'YES' : 'NO'}`);
console.log(`🔑 Webhook Secret loaded: ${webhookSecret ? 'YES' : 'NO'}`);

const stripe = new Stripe(stripeSecretKey);

export const POST: APIRoute = async ({ request }) => {
    try {
        const sig = request.headers.get('stripe-signature');

        if (!sig || !webhookSecret) {
            return new Response(
                JSON.stringify({ message: 'Firma o secreto webhook faltante' }),
                { status: 400, headers: { 'Content-Type': 'application/json' } }
            );
        }

        const body = await request.text();
        let event: Stripe.Event;

        try {
            event = stripe.webhooks.constructEvent(body, sig, webhookSecret);
        } catch (err) {
            console.error('Error verificando webhook:', err instanceof Error ? err.message : err);
            return new Response(
                JSON.stringify({ message: 'Firma webhook inválida' }),
                { status: 400, headers: { 'Content-Type': 'application/json' } }
            );
        }

        // Manejar eventos
        if (event.type === 'checkout.session.completed') {
            const session = event.data.object as Stripe.Checkout.Session;

            // Extraer datos del metadata
            const planId = session.metadata?.plan_id;
            const userId = session.metadata?.user_id;

            if (planId && userId) {
                try {
                    // Crear suscripción en la BD
                    await createUserSubscription({
                        user_id: userId,
                        plan_id: planId,
                        status: 'active',
                        stripe_subscription_id: session.subscription as string,
                    });

                    // Obtener datos del usuario y plan para enviar correo
                    try {
                        const userProfile = await getProfile(userId);
                        const plans = await getSubscriptionPlans();
                        const selectedPlan = plans.find((p: any) => p.id === planId);

                        if (userProfile && selectedPlan) {
                            await sendSubscriptionConfirmationEmail(
                                userProfile.email,
                                userProfile.full_name || 'Usuario',
                                selectedPlan.display_name,
                                selectedPlan.price_monthly,
                                'mensual'
                            );
                            console.log(`📧 Correo de confirmación de suscripción enviado a ${userProfile.email}`);
                        }
                    } catch (emailError) {
                        console.error(`⚠️ Error al enviar correo de suscripción: ${emailError}`);
                        // No interrumpimos si falla el correo
                    }

                    console.log(`✅ Suscripción creada para usuario ${userId}, plan ${planId}`);
                } catch (err) {
                    console.error('Error creando suscripción:', err);
                    return new Response(
                        JSON.stringify({
                            message: 'Error creando suscripción en BD',
                        }),
                        { status: 500, headers: { 'Content-Type': 'application/json' } }
                    );
                }
            }
        }

        if (event.type === 'customer.subscription.updated') {
            const subscription = event.data.object as Stripe.Subscription;
            console.log(`📝 Suscripción actualizada: ${subscription.id}`);
        }

        if (event.type === 'customer.subscription.deleted') {
            const subscription = event.data.object as Stripe.Subscription;
            console.log(`❌ Suscripción cancelada: ${subscription.id}`);
            
            // Enviar correo de cancelación
            try {
                // Buscar la suscripción en nuestra BD por stripe_subscription_id
                const { data } = await (await import('../../../lib/supabase')).supabase
                    .from('subscriptions')
                    .select('user_id, plan_id')
                    .eq('stripe_subscription_id', subscription.id)
                    .single();

                if (data) {
                    const userProfile = await getProfile(data.user_id);
                    const plans = await getSubscriptionPlans();
                    const cancelledPlan = plans.find((p: any) => p.id === data.plan_id);

                    if (userProfile && cancelledPlan) {
                        await sendSubscriptionCancelledEmail(
                            userProfile.email,
                            userProfile.full_name || 'Usuario',
                            cancelledPlan.display_name
                        );
                        console.log(`📧 Correo de cancelación de suscripción enviado a ${userProfile.email}`);
                    }
                }
            } catch (emailError) {
                console.error(`⚠️ Error al enviar correo de cancelación: ${emailError}`);
                // No interrumpimos si falla el correo
            }
        }

        return new Response(
            JSON.stringify({ received: true }),
            { status: 200, headers: { 'Content-Type': 'application/json' } }
        );
    } catch (error) {
        console.error('Error procesando webhook:', error);
        return new Response(
            JSON.stringify({
                message: error instanceof Error ? error.message : 'Error desconocido',
            }),
            { status: 500, headers: { 'Content-Type': 'application/json' } }
        );
    }
};
