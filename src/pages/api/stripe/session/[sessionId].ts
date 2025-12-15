import type { APIRoute } from 'astro';
import Stripe from 'stripe';

const stripe = new Stripe(import.meta.env.STRIPE_SECRET_KEY, {
    apiVersion: '2024-11-20',
});

export const GET: APIRoute = async ({ params }) => {
    try {
        const sessionId = params.sessionId as string;

        if (!sessionId) {
            return new Response(
                JSON.stringify({ message: 'Session ID requerido' }),
                { status: 400, headers: { 'Content-Type': 'application/json' } }
            );
        }

        const session = await stripe.checkout.sessions.retrieve(sessionId);

        return new Response(
            JSON.stringify({
                id: session.id,
                payment_status: session.payment_status,
                customer_email: session.customer_email,
                subscription: session.subscription,
                metadata: session.metadata,
                total_details: session.total_details,
            }),
            { status: 200, headers: { 'Content-Type': 'application/json' } }
        );
    } catch (error) {
        console.error('Error fetching Stripe session:', error);
        return new Response(
            JSON.stringify({
                message: error instanceof Error ? error.message : 'Error desconocido',
            }),
            { status: 500, headers: { 'Content-Type': 'application/json' } }
        );
    }
};
