import nodemailer from 'nodemailer';

interface EmailPayload {
    to: Array<{ email: string; name?: string }>;
    sender: { email: string; name?: string };
    subject: string;
    htmlContent: string;
}

let transporter: any = null;

function getTransporter() {
    if (!transporter) {
        const gmailUser = import.meta.env.GMAIL_USER;
        const gmailPassword = import.meta.env.GMAIL_PASSWORD;

        if (!gmailUser || !gmailPassword) {
            throw new Error('GMAIL_USER o GMAIL_PASSWORD no configuradas');
        }

        console.log(`🔧 Inicializando transporte de Gmail para: ${gmailUser}`);

        transporter = nodemailer.createTransport({
            service: 'gmail',
            auth: {
                user: gmailUser,
                pass: gmailPassword, // Usar contraseña de aplicación, no la contraseña normal
            },
        });
    }

    return transporter;
}

export async function sendEmailViaMailer(payload: EmailPayload) {
    try {
        console.log("📧 Enviando correo a través de Gmail SMTP...");
        console.log(`📨 Para: ${payload.to.map(t => t.email).join(', ')}`);
        console.log(`📌 Asunto: ${payload.subject}`);

        const transporter = getTransporter();

        // Preparar destinatarios
        const toAddresses = payload.to.map(t => 
            t.name ? `${t.name} <${t.email}>` : t.email
        ).join(', ');

        const mailOptions = {
            from: `${payload.sender.name || 'SoftControl CRM'} <${payload.sender.email}>`,
            to: toAddresses,
            subject: payload.subject,
            html: payload.htmlContent,
        };

        console.log(`📤 Enviando correo...`);

        const info = await transporter.sendMail(mailOptions);

        console.log("✅ Correo enviado exitosamente");
        console.log(`📬 Message ID: ${info.messageId}`);
        
        return {
            success: true,
            messageId: info.messageId,
            response: info.response,
        };

    } catch (error) {
        console.error("❌ Error en Mailer:", error);
        throw error;
    }
}
