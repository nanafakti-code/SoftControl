import { sendEmailViaMailer } from "../../../lib/mailer";
import type { APIRoute } from 'astro';

export const GET: APIRoute = async () => {
    try {
        console.log("🧪 TEST: Iniciando prueba de envío de correo con Mailer");
        
        const result = await sendEmailViaMailer({
            to: [{ email: "softcontrolcrm@gmail.com", name: "SoftControl Test" }],
            sender: { email: "softcontrolcrm@gmail.com", name: "SoftControl CRM" },
            subject: "🧪 TEST - SoftControl CRM",
            htmlContent: `
                <h1>Prueba de Envío</h1>
                <p>Si recibes este correo, ¡el sistema funciona correctamente!</p>
                <p>Timestamp: ${new Date().toISOString()}</p>
                <hr>
                <p><strong>Sistema:</strong> SoftControl CRM</p>
                <p><strong>Proveedor:</strong> Mailer</p>
            `,
        });

        console.log("✅ TEST: Respuesta de Mailer:", result);

        return new Response(
            JSON.stringify({
                success: true,
                message: "Correo de prueba enviado a través de Mailer",
                result,
            }),
            {
                status: 200,
                headers: { "Content-Type": "application/json" },
            }
        );
    } catch (error) {
        console.error("❌ TEST: Error:", error);
        return new Response(
            JSON.stringify({
                success: false,
                error: error instanceof Error ? error.message : "Error desconocido",
            }),
            {
                status: 500,
                headers: { "Content-Type": "application/json" },
            }
        );
    }
}

export const POST = GET;
