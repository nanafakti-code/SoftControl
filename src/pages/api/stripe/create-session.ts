import type { APIRoute } from 'astro';
import Stripe from 'stripe';
import { getSubscriptionPlans } from '../../lib/supabase';

const stripe = new Stripe(import.meta.env.STRIPE_SECRET_KEY);

export const POST: APIRoute = async ({ request }) => {
    try {
        const { planId, userId, userEmail, successUrl, cancelUrl } = await request.json();

        if (!planId || !userId || !userEmail) {
            return new Response(
                JSON.stringify({ message: 'Parámetros requeridos: planId, userId, userEmail' }),
                { status: 400, headers: { 'Content-Type': 'application/json' } }
            );
        }

        // Obtener los planes y encontrar el seleccionado
        const plans = await getSubscriptionPlans();
        const selectedPlan = plans.find((p: any) => p.id === planId);

        if (!selectedPlan) {
            return new Response(
                JSON.stringify({ message: 'Plan no encontrado' }),
                { status: 404, headers: { 'Content-Type': 'application/json' } }
            );
        }

        // Crear sesión de Stripe Checkout
        const session = await stripe.checkout.sessions.create({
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
            success_url: `${successUrl}?session_id={CHECKOUT_SESSION_ID}`,
            cancel_url: cancelUrl,
            metadata: {
                plan_id: planId,
                user_id: userId,
            },
        });

        return new Response(
            JSON.stringify({
                sessionId: session.id,
                publishableKey: import.meta.env.PUBLIC_STRIPE_PUBLIC_KEY,
            }),
            { status: 200, headers: { 'Content-Type': 'application/json' } }
        );
    } catch (error) {
        console.error('Error creating Stripe session:', error);
        return new Response(
            JSON.stringify({
                message: error instanceof Error ? error.message : 'Error desconocido',
            }),
            { status: 500, headers: { 'Content-Type': 'application/json' } }
        );
    }
};
