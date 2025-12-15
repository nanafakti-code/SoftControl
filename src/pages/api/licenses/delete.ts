import { deleteLicense, getUser } from "../../../lib/supabase";

export async function POST({ request }: any) {
    try {
        const user = await getUser();
        if (!user) {
            return new Response(
                JSON.stringify({ error: "No autenticado" }),
                { status: 401, headers: { "Content-Type": "application/json" } }
            );
        }

        const body = await request.json();
        const { licenseId } = body;

        if (!licenseId) {
            return new Response(
                JSON.stringify({ error: "ID de licencia requerido" }),
                { status: 400, headers: { "Content-Type": "application/json" } }
            );
        }

        await deleteLicense(licenseId);

        return new Response(
            JSON.stringify({ success: true, message: "Licencia eliminada correctamente" }),
            { status: 200, headers: { "Content-Type": "application/json" } }
        );
    } catch (error) {
        console.error("Error deleting license:", error);
        return new Response(
            JSON.stringify({ error: "Error al eliminar la licencia" }),
            { status: 500, headers: { "Content-Type": "application/json" } }
        );
    }
}
