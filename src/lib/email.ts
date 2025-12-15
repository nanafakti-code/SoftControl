import { sendEmailViaMailer } from "./mailer";

interface EmailOptions {
    to: string;
    subject: string;
    html: string;
    from?: string;
}

const FROM_EMAIL = "softcontrolcrm@gmail.com";

/**
 * Envía un correo de bienvenida cuando se crea un nuevo cliente
 */
export async function sendClientWelcomeEmail(clientEmail: string, clientName: string, companyName: string = "SoftControl CRM") {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #3b82f6, #2563eb); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
                .company-info { background: #dbeafe; padding: 15px; border-left: 4px solid #3b82f6; border-radius: 5px; margin: 15px 0; }
                .button { display: inline-block; background: #3b82f6; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>¡Bienvenido a SoftControl CRM!</h1>
                </div>
                <div class="content">
                    <p>Hola ${clientName},</p>
                    <p>Te damos la bienvenida a nuestro sistema. Has sido registrado como cliente de <strong>${companyName}</strong> en SoftControl CRM.</p>
                    <div class="company-info">
                        <p><strong>Empresa:</strong> ${companyName}</p>
                        <p><strong>Fecha de registro:</strong> ${new Date().toLocaleDateString('es-ES')}</p>
                    </div>
                    <p>A través de esta plataforma podrás:</p>
                    <ul>
                        <li>Gestionar tus licencias y productos</li>
                        <li>Acceder a información de tus suscripciones</li>
                        <li>Contactar con soporte cuando lo necesites</li>
                    </ul>
                    <p>Si tienes alguna pregunta o necesitas asistencia, no dudes en contactarnos.</p>
                    <p>Saludos,<br>El equipo de ${companyName}</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: clientEmail,
        subject: `Bienvenido a SoftControl CRM - ${companyName}`,
        html,
    });
}

/**
 * Envía un correo de notificación de licencia próxima a vencer
 */
export async function sendLicenseExpiringEmail(clientEmail: string, clientName: string, licenseId: string, expirationDate: string) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #f59e0b, #d97706); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #fef3c7; padding: 20px; border-radius: 0 0 8px 8px; }
                .warning { color: #b45309; font-weight: bold; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>⚠️ Licencia Próxima a Vencer</h1>
                </div>
                <div class="content">
                    <p>Hola ${clientName},</p>
                    <p><span class="warning">Tu licencia (ID: ${licenseId}) está próxima a vencer el ${expirationDate}.</span></p>
                    <p>Por favor, renueva tu licencia antes de esta fecha para evitar interrupciones en el servicio.</p>
                    <p>Contacta con nuestro equipo de soporte si necesitas ayuda.</p>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: clientEmail,
        subject: "⚠️ Tu licencia está próxima a vencer",
        html,
    });
}

/**
 * Envía un correo de confirmación de nuevo producto
 */
export async function sendProductCreatedEmail(clientEmail: string, clientName: string, productName: string, productId: string) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #10b981, #059669); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #d1fae5; padding: 20px; border-radius: 0 0 8px 8px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>✓ Nuevo Producto Registrado</h1>
                </div>
                <div class="content">
                    <p>Hola ${clientName},</p>
                    <p>El producto <strong>${productName}</strong> (ID: ${productId}) ha sido registrado exitosamente en el sistema.</p>
                    <p>Ya puedes asignar licencias a este producto.</p>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: clientEmail,
        subject: "Nuevo producto registrado: " + productName,
        html,
    });
}

/**
 * Envía un correo de confirmación de licencia al cliente
 */
export async function sendLicensePurchaseEmail(
    clientEmail: string,
    clientName: string,
    productName: string,
    licenseDays: number,
    licenseId: string,
    expirationDate: string
) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #8b5cf6, #7c3aed); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f3e8ff; padding: 20px; border-radius: 0 0 8px 8px; }
                .details { background: white; padding: 15px; border-left: 4px solid #8b5cf6; margin: 15px 0; }
                .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
                .detail-row:last-child { border-bottom: none; }
                .label { font-weight: bold; color: #7c3aed; }
                .value { color: #333; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>✓ Licencia Comprada Exitosamente</h1>
                </div>
                <div class="content">
                    <p>Hola ${clientName},</p>
                    <p>¡Felicidades! Tu licencia ha sido activada exitosamente en el sistema SoftControl CRM.</p>
                    
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Producto:</span>
                            <span class="value">${productName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">ID de Licencia:</span>
                            <span class="value">${licenseId}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Duración:</span>
                            <span class="value">${licenseDays} días</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Vence el:</span>
                            <span class="value">${expirationDate}</span>
                        </div>
                    </div>
                    
                    <p>Tu licencia está activa y lista para usar. Si tienes alguna pregunta o necesitas soporte, no dudes en contactarnos.</p>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: clientEmail,
        subject: `Licencia Comprada: ${productName}`,
        html,
    });
}

/**
 * Envía un correo al administrador cuando se compra una licencia
 */
export async function sendLicenseSaleNotificationEmail(
    adminEmail: string,
    clientName: string,
    clientEmail: string,
    productName: string,
    licenseDays: number,
    licenseId: string,
    expirationDate: string
) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #0ea5e9, #0284c7); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #e0f2fe; padding: 20px; border-radius: 0 0 8px 8px; }
                .details { background: white; padding: 15px; border-left: 4px solid #0ea5e9; margin: 15px 0; }
                .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
                .detail-row:last-child { border-bottom: none; }
                .label { font-weight: bold; color: #0284c7; }
                .value { color: #333; }
                .success { background: #dcfce7; padding: 10px; border-left: 4px solid #22c55e; margin: 10px 0; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>💰 Nueva Licencia Vendida</h1>
                </div>
                <div class="content">
                    <p>Se ha registrado una nueva venta de licencia en el sistema.</p>
                    
                    <div class="success">
                        <strong>✓ Licencia activada correctamente</strong>
                    </div>
                    
                    <h3>Información del Cliente</h3>
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Nombre:</span>
                            <span class="value">${clientName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Correo:</span>
                            <span class="value">${clientEmail}</span>
                        </div>
                    </div>
                    
                    <h3>Detalles de la Licencia</h3>
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Producto:</span>
                            <span class="value">${productName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">ID de Licencia:</span>
                            <span class="value">${licenseId}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Duración:</span>
                            <span class="value">${licenseDays} días</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Vence el:</span>
                            <span class="value">${expirationDate}</span>
                        </div>
                    </div>
                    
                    <p>Accede al panel de administración para más detalles.</p>
                    <p>Saludos,<br>Sistema SoftControl CRM</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: adminEmail,
        subject: `[VENTA] Licencia vendida a ${clientName}`,
        html,
    });
}

/**
 * Envía un correo de notificación cuando se edita una licencia al cliente
 */
export async function sendLicenseUpdateEmailToClient(
    clientEmail: string,
    clientName: string,
    productName: string,
    licenseId: string,
    startDate: string,
    endDate: string | null,
    status: string
) {
    const statusLabel = {
        "activa": "Activa ✓",
        "inactiva": "Inactiva ✗",
        "pendiente_pago": "Pendiente de Pago ⏳"
    }[status] || status;

    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #3b82f6, #2563eb); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
                .details { background: white; padding: 15px; border-left: 4px solid #3b82f6; margin: 15px 0; }
                .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
                .detail-row:last-child { border-bottom: none; }
                .label { font-weight: bold; color: #2563eb; }
                .value { color: #333; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>📝 Tu Licencia ha sido Actualizada</h1>
                </div>
                <div class="content">
                    <p>Hola ${clientName},</p>
                    <p>Te informamos que tu licencia ha sido actualizada en el sistema SoftControl CRM.</p>
                    
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Producto:</span>
                            <span class="value">${productName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">ID de Licencia:</span>
                            <span class="value">${licenseId}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Fecha de Inicio:</span>
                            <span class="value">${startDate}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Fecha de Vencimiento:</span>
                            <span class="value">${endDate || "Perpetua"}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Estado:</span>
                            <span class="value">${statusLabel}</span>
                        </div>
                    </div>
                    
                    <p>Si tienes alguna pregunta, no dudes en contactarnos.</p>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: clientEmail,
        subject: `Licencia Actualizada: ${productName}`,
        html,
    });
}

/**
 * Envía un correo de notificación cuando se edita una licencia al administrador
 */
export async function sendLicenseUpdateEmailToAdmin(
    adminEmail: string,
    clientName: string,
    clientEmail: string,
    productName: string,
    licenseId: string,
    startDate: string,
    endDate: string | null,
    status: string
) {
    const statusLabel = {
        "activa": "Activa ✓",
        "inactiva": "Inactiva ✗",
        "pendiente_pago": "Pendiente de Pago ⏳"
    }[status] || status;

    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #0ea5e9, #0284c7); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #e0f2fe; padding: 20px; border-radius: 0 0 8px 8px; }
                .details { background: white; padding: 15px; border-left: 4px solid #0ea5e9; margin: 15px 0; }
                .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
                .detail-row:last-child { border-bottom: none; }
                .label { font-weight: bold; color: #0284c7; }
                .value { color: #333; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>📝 Licencia Actualizada</h1>
                </div>
                <div class="content">
                    <p>Se ha actualizado una licencia en el sistema.</p>
                    
                    <h3>Información del Cliente</h3>
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Nombre:</span>
                            <span class="value">${clientName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Correo:</span>
                            <span class="value">${clientEmail}</span>
                        </div>
                    </div>
                    
                    <h3>Detalles de la Licencia</h3>
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Producto:</span>
                            <span class="value">${productName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">ID de Licencia:</span>
                            <span class="value">${licenseId}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Fecha de Inicio:</span>
                            <span class="value">${startDate}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Fecha de Vencimiento:</span>
                            <span class="value">${endDate || "Perpetua"}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Estado:</span>
                            <span class="value">${statusLabel}</span>
                        </div>
                    </div>
                    
                    <p>Accede al panel de administración para más detalles.</p>
                    <p>Saludos,<br>Sistema SoftControl CRM</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: adminEmail,
        subject: `[ACTUALIZACIÓN] Licencia actualizada para ${clientName}`,
        html,
    });
}

/**
 * Envía un correo de notificación cuando se edita un producto al administrador
 */
export async function sendProductUpdateEmailToAdmin(
    adminEmail: string,
    productName: string,
    productId: string,
    description?: string,
    priceOnePayment?: number,
    priceSubscription?: number
) {
    const formatPrice = (price?: number) => {
        if (!price) return "No especificado";
        return new Intl.NumberFormat("es-ES", {
            style: "currency",
            currency: "EUR",
        }).format(price);
    };

    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #10b981, #059669); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #d1fae5; padding: 20px; border-radius: 0 0 8px 8px; }
                .details { background: white; padding: 15px; border-left: 4px solid #10b981; margin: 15px 0; }
                .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
                .detail-row:last-child { border-bottom: none; }
                .label { font-weight: bold; color: #059669; }
                .value { color: #333; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>📦 Producto Actualizado</h1>
                </div>
                <div class="content">
                    <p>Se ha actualizado un producto en el sistema.</p>
                    
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Producto:</span>
                            <span class="value">${productName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">ID:</span>
                            <span class="value">${productId}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Descripción:</span>
                            <span class="value">${description || "Sin descripción"}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Pago Único:</span>
                            <span class="value">${formatPrice(priceOnePayment)}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Suscripción Mensual:</span>
                            <span class="value">${formatPrice(priceSubscription)}</span>
                        </div>
                    </div>
                    
                    <p>Accede al panel de administración para más detalles.</p>
                    <p>Saludos,<br>Sistema SoftControl CRM</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: adminEmail,
        subject: `[ACTUALIZACIÓN] Producto actualizado: ${productName}`,
        html,
    });
}

/**
 * Envía un correo de notificación cuando se edita un cliente al administrador
 */
export async function sendClientUpdateEmailToAdmin(
    adminEmail: string,
    clientName: string,
    clientEmail: string,
    clientPhone?: string,
    clientCompany?: string
) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #8b5cf6, #7c3aed); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f3e8ff; padding: 20px; border-radius: 0 0 8px 8px; }
                .details { background: white; padding: 15px; border-left: 4px solid #8b5cf6; margin: 15px 0; }
                .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
                .detail-row:last-child { border-bottom: none; }
                .label { font-weight: bold; color: #7c3aed; }
                .value { color: #333; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>👤 Cliente Actualizado</h1>
                </div>
                <div class="content">
                    <p>Se ha actualizado un cliente en el sistema.</p>
                    
                    <div class="details">
                        <div class="detail-row">
                            <span class="label">Nombre:</span>
                            <span class="value">${clientName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Correo:</span>
                            <span class="value">${clientEmail}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Teléfono:</span>
                            <span class="value">${clientPhone || "No especificado"}</span>
                        </div>
                        <div class="detail-row">
                            <span class="label">Empresa:</span>
                            <span class="value">${clientCompany || "No especificada"}</span>
                        </div>
                    </div>
                    
                    <p>Accede al panel de administración para más detalles.</p>
                    <p>Saludos,<br>Sistema SoftControl CRM</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: adminEmail,
        subject: `[ACTUALIZACIÓN] Cliente actualizado: ${clientName}`,
        html,
    });
}

/**
 * Envía un correo de bienvenida cuando el superadmin crea un nuevo usuario
 */
export async function sendUserWelcomeEmail(userEmail: string, userName: string, tempPassword: string) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #3b82f6, #2563eb); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
                .credentials { background: #e0e7ff; padding: 15px; border-radius: 5px; margin: 15px 0; font-family: monospace; }
                .button { display: inline-block; background: #3b82f6; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>¡Bienvenido a SoftControl CRM!</h1>
                </div>
                <div class="content">
                    <p>Hola ${userName},</p>
                    <p>Has sido registrado en el sistema SoftControl CRM. Aquí están tus credenciales de acceso:</p>
                    <div class="credentials">
                        <p><strong>Correo:</strong> ${userEmail}</p>
                        <p><strong>Contraseña temporal:</strong> ${tempPassword}</p>
                    </div>
                    <p style="color: #dc2626;"><strong>Importante:</strong> Te recomendamos cambiar tu contraseña al primer inicio de sesión.</p>
                    <a href="http://localhost:4321/login" class="button">Ir al Login</a>
                    <p>Si tienes alguna pregunta, no dudes en contactarnos.</p>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: userEmail,
        subject: "Bienvenido a SoftControl CRM - Credenciales de Acceso",
        html,
    });
}

/**
 * Envía un correo de confirmación cuando un usuario adquiere un plan
 */
export async function sendSubscriptionConfirmationEmail(userEmail: string, userName: string, planName: string, price: number, billingCycle: string) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #10b981, #059669); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
                .plan-info { background: #ecfdf5; padding: 15px; border-left: 4px solid #10b981; border-radius: 5px; margin: 15px 0; }
                .button { display: inline-block; background: #10b981; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>¡Suscripción Confirmada!</h1>
                </div>
                <div class="content">
                    <p>Hola ${userName},</p>
                    <p>¡Gracias por adquirir tu plan! Tu suscripción ha sido confirmada.</p>
                    <div class="plan-info">
                        <p><strong>Plan:</strong> ${planName}</p>
                        <p><strong>Precio:</strong> €${price}/${billingCycle}</p>
                        <p><strong>Estado:</strong> ✓ Activo</p>
                    </div>
                    <p>Ahora puedes acceder a todas las funcionalidades del plan. Si tienes alguna pregunta, no dudes en contactarnos.</p>
                    <a href="http://localhost:4321/subscriptions/manage" class="button">Ver mi Suscripción</a>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: userEmail,
        subject: "Suscripción Confirmada",
        html,
    });
}

/**
 * Envía un correo de confirmación cuando un usuario cancela su suscripción
 */
export async function sendSubscriptionCancelledEmail(userEmail: string, userName: string, planName: string) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #ef4444, #dc2626); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
                .notice { background: #fef2f2; padding: 15px; border-left: 4px solid #ef4444; border-radius: 5px; margin: 15px 0; }
                .button { display: inline-block; background: #3b82f6; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>Suscripción Cancelada</h1>
                </div>
                <div class="content">
                    <p>Hola ${userName},</p>
                    <p>Tu suscripción ha sido cancelada exitosamente.</p>
                    <div class="notice">
                        <p><strong>Plan cancelado:</strong> ${planName}</p>
                        <p><strong>Fecha de cancelación:</strong> ${new Date().toLocaleDateString('es-ES')}</p>
                        <p><strong>Nuevo plan:</strong> Free (limitado)</p>
                    </div>
                    <p>Lamentamos verte ir. Si hay algo que no te gustó del plan, nos gustaría saberlo.</p>
                    <a href="http://localhost:4321/pricing" class="button">Ver otros planes</a>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: userEmail,
        subject: "Suscripción Cancelada",
        html,
    });
}

/**
 * Envía un correo de confirmación cuando un cliente adquiere una licencia
 */
export async function sendLicensePurchaseConfirmationEmail(clientEmail: string, clientName: string, productName: string, licenseKey: string, licenseType: string) {
    const html = `
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(to right, #8b5cf6, #7c3aed); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
                .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
                .license-key { background: #f3e8ff; padding: 15px; border-radius: 5px; margin: 15px 0; font-family: monospace; }
                .license-key input { width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 3px; font-family: monospace; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>¡Licencia Adquirida!</h1>
                </div>
                <div class="content">
                    <p>Hola ${clientName},</p>
                    <p>Tu licencia ha sido procesada exitosamente. Aquí están los detalles:</p>
                    <div class="license-key">
                        <p><strong>Producto:</strong> ${productName}</p>
                        <p><strong>Tipo de licencia:</strong> ${licenseType === 'licencia_unica' ? 'Licencia Única' : 'Suscripción'}</p>
                        <p><strong>Clave de licencia:</strong></p>
                        <p style="word-break: break-all; background: white; padding: 10px; border-radius: 3px;">${licenseKey}</p>
                    </div>
                    <p>Guarda tu clave de licencia en un lugar seguro. La necesitarás para activar el producto.</p>
                    <p>Si tienes alguna pregunta, no dudes en contactarnos.</p>
                    <p>Saludos,<br>El equipo de SoftControl</p>
                </div>
            </div>
        </body>
        </html>
    `;

    return sendEmail({
        to: clientEmail,
        subject: "Tu Licencia ha sido Procesada",
        html,
    });
}

/**
 * Función genérica para enviar correos
 */
async function sendEmail({ to, subject, html, from = FROM_EMAIL }: EmailOptions) {
    try {
        console.log("📧 Intentando enviar correo...");
        console.log(`  De: ${from}`);
        console.log(`  Para: ${to}`);
        console.log(`  Asunto: ${subject}`);

        const result = await sendEmailViaMailer({
            to: [{ email: to }],
            sender: { email: from, name: "SoftControl CRM" },
            subject: subject,
            htmlContent: html,
        });

        console.log("✅ Correo enviado exitosamente");
        
        return result;
    } catch (error) {
        console.error("⚠️ No se pudo enviar el correo:", error);
        console.log("💡 Consejo: Verifica que:");
        console.log("   1. Tu API key de Mailer sea correcta");
        console.log("   2. Tu cuenta de Mailer esté activa");
        console.log("   3. El cliente se creó correctamente (el email es opcional)");
        // No lanzamos el error para permitir que el cliente se cree igualmente
        return null;
    }
}
