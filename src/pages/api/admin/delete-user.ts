import type { APIRoute } from 'astro';
import { createClient } from '@supabase/supabase-js';

export const POST: APIRoute = async ({ request }) => {
    try {
        const supabaseUrl = process.env.PUBLIC_SUPABASE_URL;
        const supabaseAnonKey = process.env.PUBLIC_SUPABASE_ANON_KEY;

        if (!supabaseUrl || !supabaseAnonKey) {
            return new Response(JSON.stringify({ error: 'Error de configuración' }), {
                status: 500,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        const { userId } = await request.json();

        if (!userId) {
            return new Response(JSON.stringify({ error: 'User ID requerido' }), {
                status: 400,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        const supabase = createClient(supabaseUrl, supabaseAnonKey);

        // Obtener usuario actual
        const { data: { user: currentUser } } = await supabase.auth.getUser();

        if (!currentUser) {
            return new Response(JSON.stringify({ error: 'No autenticado' }), {
                status: 401,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        // Verificar que es superadmin
        const { data: profile } = await supabase
            .from('profiles')
            .select('role')
            .eq('id', currentUser.id)
            .single();

        if (profile?.role !== 'superadmin') {
            return new Response(JSON.stringify({ error: 'No tienes permiso' }), {
                status: 403,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        if (userId === currentUser.id) {
            return new Response(JSON.stringify({ error: 'No puedes eliminarte a ti mismo' }), {
                status: 400,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        // Eliminar del profile
        const { error: deleteError } = await supabase
            .from('profiles')
            .delete()
            .eq('id', userId);

        if (deleteError) {
            console.error('Error:', deleteError);
            return new Response(JSON.stringify({ error: deleteError.message }), {
                status: 500,
                headers: { 'Content-Type': 'application/json' }
            });
        }

        return new Response(JSON.stringify({ success: true, message: 'Usuario eliminado' }), {
            status: 200,
            headers: { 'Content-Type': 'application/json' }
        });

    } catch (error) {
        console.error('Error:', error);
        return new Response(JSON.stringify({ 
            error: error instanceof Error ? error.message : 'Error desconocido'
        }), {
            status: 500,
            headers: { 'Content-Type': 'application/json' }
        });
    }
};
