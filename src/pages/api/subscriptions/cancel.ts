import type { APIRoute } from 'astro';
import { cancelUserSubscription, getProfile, getSubscriptionPlans, getUserSubscription } from '../../../lib/supabase';
import { createClient } from '@supabase/supabase-js';
import { sendSubscriptionCancelledEmail } from '../../../lib/email';

export const POST: APIRoute = async ({ request, cookies, redirect }) => {
    try {
        // Obtener token de la cookie - intentar múltiples nombres posibles
        let token = cookies.get('sb-' + import.meta.env.PUBLIC_SUPABASE_PROJECT_ID + '-auth-token')?.value;
        
        // Si no encontró con el nombre prefijo, buscar en todas las cookies
        if (!token) {
            const cookieHeader = request.headers.get('cookie');
            if (cookieHeader) {
                const cookies_array = cookieHeader.split(';');
                for (const cookie of cookies_array) {
                    if (cookie.includes('auth-token')) {
                        token = cookie.split('=')[1].trim();
                        break;
                    }
                }
            }
        }

        if (!token) {
            console.error('Auth token not found in cookies');
            return new Response(JSON.stringify({ error: 'No autenticado' }), {
                status: 401,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        // Crear cliente de Supabase con el token
        const supabase = createClient(
            import.meta.env.PUBLIC_SUPABASE_URL,
            import.meta.env.PUBLIC_SUPABASE_ANON_KEY,
            {
                global: {
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                },
            }
        );

        // Obtener usuario autenticado
        const { data: { user }, error: userError } = await supabase.auth.getUser();

        if (userError || !user) {
            console.error('User error:', userError);
            return new Response(JSON.stringify({ error: 'No autenticado' }), {
                status: 401,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        // Obtener datos de la suscripción actual para el correo
        console.log(`📧 Obteniendo datos para enviar correo de cancelación para usuario: ${user.id}`);
        try {
            const currentSubscription = await getUserSubscription(user.id);
            console.log(`📋 Suscripción encontrada:`, currentSubscription);
            
            const userProfile = await getProfile(user.id);
            console.log(`👤 Perfil encontrado:`, userProfile);
            
            const plans = await getSubscriptionPlans();
            console.log(`💰 Planes encontrados: ${plans.length}`);
            
            if (currentSubscription && userProfile) {
                console.log(`🔍 Buscando plan con ID: ${currentSubscription.plan_id}`);
                const currentPlan = plans.find((p: any) => p.id === currentSubscription.plan_id);
                console.log(`📌 Plan encontrado:`, currentPlan);
                
                // Enviar correo de cancelación
                if (currentPlan && userProfile.email) {
                    console.log(`📧 Enviando correo a: ${userProfile.email}`);
                    const emailResult = await sendSubscriptionCancelledEmail(
                        userProfile.email,
                        userProfile.full_name || userProfile.email,
                        currentPlan.display_name
                    );
                    console.log(`✅ Correo de cancelación de suscripción enviado a ${userProfile.email}`);
                    console.log(`📬 Resultado del envío:`, emailResult);
                } else {
                    console.warn(`⚠️ No se puede enviar correo: Plan encontrado=${!!currentPlan}, Email=${userProfile.email}`);
                }
            } else {
                console.warn(`⚠️ Datos incompletos para correo: Suscripción=${!!currentSubscription}, Perfil=${!!userProfile}`);
            }
        } catch (emailError) {
            console.error(`❌ Error al enviar correo de cancelación:`, emailError);
            // No interrumpimos el flujo si falla el correo
        }

        // Cancelar suscripción
        await cancelUserSubscription(user.id);

        // Redirigir al dashboard con mensaje de éxito
        return redirect('/subscriptions/manage?cancelled=true');

    } catch (error) {
        console.error('Error cancelling subscription:', error);
        return new Response(JSON.stringify({
            error: 'Error al cancelar la suscripción',
            details: error instanceof Error ? error.message : 'Unknown error'
        }), {
            status: 500,
            headers: { 'Content-Type': 'application/json' }
        });
    }
};
