import type { APIRoute } from 'astro';
import Stripe from 'stripe';
import { supabase, getUserSubscription, getSubscriptionPlans, getProfile } from '../../../lib/supabase';

// Debug: Verificar que la clave se está cargando correctamente
const stripeSecretKey = import.meta.env.STRIPE_SECRET_KEY;
console.log(`🔑 Stripe Secret Key: ${stripeSecretKey ? stripeSecretKey.substring(0, 10) + '...' : 'NO LOADED'}`);

const stripe = new Stripe(stripeSecretKey);

export const POST: APIRoute = async ({ request, url }) => {
    try {
        // Obtener datos del formulario
        const formData = await request.formData();
        const userId = formData.get('user_id') as string;
        const planId = formData.get('plan_id') as string;

        console.log(`📋 DEBUG Subscribe:`, { userId, planId });

        if (!userId || !planId) {
            console.error(`❌ Parámetros faltantes:`, { userId, planId });
            return new Response(JSON.stringify({ error: 'Parámetros requeridos: user_id, plan_id' }), {
                status: 400,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        // Obtener el perfil del usuario para validar y obtener email
        let userEmail = '';
        try {
            console.log(`🔍 Buscando perfil para usuario:`, userId);
            const profile = await getProfile(userId);
            console.log(`✅ Perfil encontrado:`, profile);
            userEmail = profile.email;
        } catch (e) {
            console.error(`❌ Error getting user profile:`, e);
            return new Response(JSON.stringify({ error: 'Usuario no encontrado', details: e instanceof Error ? e.message : String(e) }), {
                status: 404,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        // Verificar si ya tiene una suscripción activa
        const existingSubscription = await getUserSubscription(userId);

        // Si ya tiene la misma suscripción, redirigir a manage
        if (existingSubscription && existingSubscription.plan_id === planId) {
            return new Response(null, {
                status: 302,
                headers: { 'Location': '/subscriptions/manage' }
            });
        }

        // Obtener los planes
        const plans = await getSubscriptionPlans();
        const selectedPlan = plans.find((p: any) => p.id === planId);

        if (!selectedPlan) {
            return new Response(
                JSON.stringify({ message: 'Plan no encontrado' }),
                { status: 404, headers: { 'Content-Type': 'application/json' } }
            );
        }

        // Obtener URL base
        const baseUrl = new URL(request.url).origin;

        // Crear sesión de Stripe Checkout
        const stripeSession = await stripe.checkout.sessions.create({
            payment_method_types: ['card'],
            line_items: [
                {
                    price_data: {
                        currency: 'eur',
                        product_data: {
                            name: selectedPlan.display_name || selectedPlan.name,
                            description: selectedPlan.description,
                        },
                        unit_amount: Math.round(selectedPlan.price_monthly * 100), // Convertir a centimos
                        recurring: {
                            interval: 'month',
                        },
                    },
                    quantity: 1,
                },
            ],
            mode: 'subscription',
            customer_email: userEmail,
            success_url: `${baseUrl}/subscriptions/success?session_id={CHECKOUT_SESSION_ID}`,
            cancel_url: `${baseUrl}/subscriptions/manage`,
            metadata: {
                plan_id: planId,
                user_id: userId,
            },
        });

        console.log(`✅ Sesión Stripe creada: ${stripeSession.id} para usuario ${userId}`);
        console.log(`URL Checkout: ${stripeSession.url}`);

        // Redirigir al Stripe Checkout usando la URL proporcionada por Stripe
        if (!stripeSession.url) {
            return new Response(JSON.stringify({ error: 'No checkout URL from Stripe' }), {
                status: 500,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        return new Response(null, {
            status: 302,
            headers: {
                'Location': stripeSession.url
            }
        });

    } catch (error) {
        console.error('Error creating subscription:', error);
        return new Response(JSON.stringify({
            error: 'Error al crear la suscripción',
            details: error instanceof Error ? error.message : 'Unknown error'
        }), {
            status: 500,
            headers: { 'Content-Type': 'application/json' }
        });
    }
};
