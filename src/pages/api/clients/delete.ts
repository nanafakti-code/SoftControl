import type { APIRoute } from 'astro';
import { deleteClient } from '../../../lib/supabase';

export const POST: APIRoute = async ({ request, redirect }) => {
    try {
        const formData = await request.formData();
        const id = formData.get('id')?.toString();

        if (!id) {
            return new Response('Missing client ID', { status: 400 });
        }

        await deleteClient(id);

        return redirect('/clients');
    } catch (error) {
        console.error('Error deleting client:', error);
        return new Response('Error deleting client', { status: 500 });
    }
};
