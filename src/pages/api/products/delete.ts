import type { APIRoute } from 'astro';
import { deleteProduct } from '../../../lib/supabase';

export const POST: APIRoute = async ({ request, redirect }) => {
    try {
        const formData = await request.formData();
        const id = formData.get('id')?.toString();

        if (!id) {
            return new Response('Missing product ID', { status: 400 });
        }

        await deleteProduct(id);

        return redirect('/products');
    } catch (error) {
        console.error('Error deleting product:', error);
        return new Response('Error deleting product', { status: 500 });
    }
};
