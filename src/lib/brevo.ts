import nodemailer from 'nodemailer';
import 'dotenv/config';

interface EmailPayload {
    to: Array<{ email: string; name?: string }>;
    sender: { email: string; name?: string };
    subject: string;
    htmlContent: string;
}

export async function sendEmailViaBrevo(payload: EmailPayload) {
    try {
        console.log("📧 Enviando correo a través de Brevo SMTP...");
        
        const brevoUser = import.meta.env.BREVO_SMTP_USER;
        const brevoPassword = import.meta.env.BREVO_SMTP_PASSWORD;
        
        console.log(`🔑 Brevo User: ${brevoUser ? 'LOADED' : 'NOT LOADED'}`);
        console.log(`🔑 Brevo Password: ${brevoPassword ? 'LOADED' : 'NOT LOADED'}`);

        // Crear transporte dentro de la función para evitar problemas con SSR
        const transporter = nodemailer.createTransport({
            host: 'smtp-relay.brevo.com',
            port: 587,
            secure: false, // TLS, no SSL
            auth: {
                user: brevoUser,
                pass: brevoPassword,
            },
        });

        const mailOptions = {
            from: payload.sender.email,
            to: payload.to.map(t => t.email).join(','),
            subject: payload.subject,
            html: payload.htmlContent,
        };

        const info = await transporter.sendMail(mailOptions);
        
        console.log("✅ Correo enviado exitosamente por Brevo");
        console.log("Message ID:", info.messageId);
        return info;
    } catch (error) {
        console.error("❌ Error en Brevo SMTP:", error);
        throw error;
    }
}

