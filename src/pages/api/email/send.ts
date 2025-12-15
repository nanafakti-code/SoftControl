import { sendClientWelcomeEmail, sendLicenseExpiringEmail, sendProductCreatedEmail } from "../../../lib/email";

export async function POST({ request }: { request: Request }) {
    if (request.method !== "POST") {
        return new Response(JSON.stringify({ error: "Method not allowed" }), {
            status: 405,
            headers: { "Content-Type": "application/json" },
        });
    }

    try {
        const body = await request.json();
        const { type, email, name, productId, productName, licenseId, expirationDate } = body;

        if (!type || !email) {
            return new Response(
                JSON.stringify({ error: "Missing required fields: type and email" }),
                { status: 400, headers: { "Content-Type": "application/json" } }
            );
        }

        let result;

        switch (type) {
            case "welcome":
                result = await sendClientWelcomeEmail(email, name || "Cliente");
                break;

            case "license-expiring":
                if (!licenseId || !expirationDate) {
                    return new Response(
                        JSON.stringify({ error: "Missing fields for license-expiring email" }),
                        { status: 400, headers: { "Content-Type": "application/json" } }
                    );
                }
                result = await sendLicenseExpiringEmail(email, name || "Cliente", licenseId, expirationDate);
                break;

            case "product-created":
                if (!productId || !productName) {
                    return new Response(
                        JSON.stringify({ error: "Missing fields for product-created email" }),
                        { status: 400, headers: { "Content-Type": "application/json" } }
                    );
                }
                result = await sendProductCreatedEmail(email, name || "Cliente", productName, productId);
                break;

            default:
                return new Response(
                    JSON.stringify({ error: "Invalid email type" }),
                    { status: 400, headers: { "Content-Type": "application/json" } }
                );
        }

        return new Response(JSON.stringify({ success: true, result }), {
            status: 200,
            headers: { "Content-Type": "application/json" },
        });
    } catch (error) {
        console.error("Error sending email:", error);
        return new Response(
            JSON.stringify({ error: error instanceof Error ? error.message : "Error sending email" }),
            { status: 500, headers: { "Content-Type": "application/json" } }
        );
    }
}
