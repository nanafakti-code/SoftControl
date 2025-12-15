import type { APIRoute } from 'astro';
import { supabase } from '../../lib/supabase';

export const POST: APIRoute = async ({ request }) => {
    try {
        const body = await request.json();
        const { email, password } = body;

        console.log(`🔍 DEBUG: Intentando login con email: ${email}`);

        // Intentar login
        const { data, error } = await supabase.auth.signInWithPassword({
            email,
            password,
        });

        console.log(`🔍 DEBUG: Respuesta de Supabase:`, { data, error });

        if (error) {
            console.error(`❌ Error de autenticación:`, error);
            return new Response(JSON.stringify({
                success: false,
                error: error.message,
                details: error,
            }), {
                status: 401,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        console.log(`✅ Login exitoso para ${email}`);
        return new Response(JSON.stringify({
            success: true,
            user: data.user,
            session: data.session,
        }), {
            status: 200,
            headers: { 'Content-Type': 'application/json' }
        });

    } catch (error) {
        console.error('Error en debug login:', error);
        return new Response(JSON.stringify({
            success: false,
            error: error instanceof Error ? error.message : 'Unknown error',
        }), {
            status: 500,
            headers: { 'Content-Type': 'application/json' }
        });
    }
};
