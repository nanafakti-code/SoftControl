import { createClient } from '@supabase/supabase-js';
import type { SupabaseClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.PUBLIC_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.PUBLIC_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
    throw new Error('Missing Supabase environment variables');
}

export const supabase: SupabaseClient = createClient(supabaseUrl, supabaseAnonKey);

// ============================================
// AUTHENTICATION FUNCTIONS
// ============================================

export async function login(email: string, password: string) {
    const { data, error } = await supabase.auth.signInWithPassword({
        email,
        password,
    });

    if (error) throw error;
    return data;
}

export async function logout() {
    const { error } = await supabase.auth.signOut();
    if (error) throw error;
}

export async function getUser() {
    const { data: { user }, error } = await supabase.auth.getUser();
    if (error) throw error;
    return user;
}

export async function getProfile(userId: string) {
    const { data, error } = await supabase
        .from('profiles')
        .select('*')
        .eq('id', userId)
        .single();

    if (error) throw error;
    return data;
}

export async function isAdmin(userId: string): Promise<boolean> {
    const profile = await getProfile(userId);
    return profile?.role === 'admin';
}

export async function isStaff(userId: string): Promise<boolean> {
    const profile = await getProfile(userId);
    return profile?.role === 'staff';
}

// ============================================
// CLIENTS FUNCTIONS
// ============================================

export async function getClients() {
    const user = await getUser();
    const isSuperAdminUser = await isSuperAdmin(user?.id || '');
    
    if (isSuperAdminUser) {
        // Si es superadmin, traer todos los perfiles con rol 'user' y 'empresa'
        const { data, error } = await supabase
            .from('profiles')
            .select(`
                id,
                email,
                full_name,
                role,
                is_active,
                created_at
            `)
            .in('role', ['user', 'empresa'])
            .order('created_at', { ascending: false });

        if (error) throw error;
        
        // Mapear para compatibilidad con el frontend
        return data?.map((profile: any) => ({
            id: profile.id,
            name: profile.full_name,
            email: profile.email,
            owner_name: profile.full_name,
            owner_email: profile.email,
            phone: '-',
            company: '-',
            is_active: profile.is_active,
            created_at: profile.created_at,
            user_id: profile.id,
            role: profile.role
        })) || [];
    } else {
        // Si no es superadmin, traer solo los clientes del usuario
        const { data, error } = await supabase
            .from('clients')
            .select('id, name, email, phone, company, is_active, created_at, user_id')
            .eq('user_id', user?.id)
            .order('created_at', { ascending: false });

        if (error) throw error;
        return data || [];
    }
}

export async function getClientById(id: string) {
    const { data, error } = await supabase
        .from('clients')
        .select('*')
        .eq('id', id)
        .single();

    if (error) throw error;
    return data;
}

export async function createClient(clientData: {
    name: string;
    email: string;
    phone?: string;
    company?: string;
}) {
    const user = await getUser();

    const { data, error } = await supabase
        .from('clients')
        .insert({
            ...clientData,
            user_id: user?.id,
        })
        .select()
        .single();

    if (error) throw error;
    return data;
}

export async function updateClient(id: string, clientData: {
    name?: string;
    email?: string;
    phone?: string;
    company?: string;
}) {
    const { data, error } = await supabase
        .from('clients')
        .update(clientData)
        .eq('id', id)
        .select()
        .single();

    if (error) throw error;
    return data;
}

export async function deleteClient(id: string) {
    const { error } = await supabase
        .from('clients')
        .delete()
        .eq('id', id);

    if (error) throw error;
}

// ============================================
// PRODUCTS FUNCTIONS
// ============================================

export async function getProducts() {
    const { data, error } = await supabase
        .from('products')
        .select('*')
        .order('created_at', { ascending: false });

    if (error) throw error;
    return data;
}

export async function getProductById(id: string) {
    const { data, error } = await supabase
        .from('products')
        .select('*')
        .eq('id', id)
        .single();

    if (error) throw error;
    return data;
}

export async function createProduct(productData: {
    name: string;
    description?: string;
    price?: number;
    sku?: string;
}) {
    const user = await getUser();
    const { data, error } = await supabase
        .from('products')
        .insert({
            ...productData,
            user_id: user?.id,
        })
        .select()
        .single();

    if (error) throw error;
    return data;
}

export async function updateProduct(id: string, productData: {
    name?: string;
    description?: string;
    price?: number;
    sku?: string;
}) {
    const { data, error } = await supabase
        .from('products')
        .update(productData)
        .eq('id', id)
        .select()
        .single();

    if (error) throw error;
    return data;
}

export async function deleteProduct(id: string) {
    const { error } = await supabase
        .from('products')
        .delete()
        .eq('id', id);

    if (error) throw error;
}

// ============================================
// LICENSES FUNCTIONS
// ============================================

export async function getLicenses(statusFilter?: string, userId?: string) {
    let userToUse = userId;
    
    if (!userToUse) {
        const user = await getUser();
        userToUse = user?.id;
    }

    if (!userToUse) {
        throw new Error('User not authenticated');
    }

    let query = supabase
        .from('licenses')
        .select(`
            *,
            products:product_id (
                id,
                name,
                description
            ),
            clients:client_id (
                id,
                name,
                email,
                company
            )
        `)
        .eq('user_id', userToUse)
        .order('created_at', { ascending: false });

    if (statusFilter) {
        query = query.eq('status', statusFilter);
    }

    const { data, error } = await query;

    if (error) throw error;
    return data || [];
}

export async function getLicenseById(id: string) {
    const { data, error } = await supabase
        .from('licenses')
        .select('*')
        .eq('id', id)
        .single();

    if (error) throw error;
    return data;
}

export async function getLicensesByClient(clientId: string) {
    const { data, error } = await supabase
        .from('licenses')
        .select('*')
        .order('created_at', { ascending: false });

    if (error) throw error;
    return data;
}

export async function createLicense(licenseData: {
    client_id: string;
    product_id: string;
    type: "licencia_unica" | "suscripción";
    start_date: string;
    end_date?: string;
    status: "activa" | "inactiva" | "pendiente_pago";
}) {
    const user = await getUser();
    
    if (!user) {
        throw new Error('User not authenticated');
    }

    // Los datos que recibimos del formulario son para licencias, pero la tabla usa otro schema
    // Mapear los datos al schema real de la tabla licenses
    const { data, error } = await supabase
        .from('licenses')
        .insert({
            user_id: user.id,
            client_id: licenseData.client_id,  // Guardar el cliente seleccionado
            product_id: licenseData.product_id,
            license_key: `LIC-${Date.now()}-${Math.random().toString(36).substr(2, 9).toUpperCase()}`,
            status: licenseData.status,
            customer_email: '', // Será llenado por el cliente
            customer_name: '', // Será llenado por el cliente
            expires_at: licenseData.end_date ? new Date(licenseData.end_date).toISOString() : null,
        })
        .select()
        .single();

    if (error) {
        console.error('Error creating license:', error);
        throw error;
    }
    return data;
}

export async function updateLicense(id: string, licenseData: {
    customer_email?: string;
    customer_name?: string;
    expires_at?: string;
    status?: 'active' | 'inactive' | 'expired' | 'suspended';
}) {
    const { data, error } = await supabase
        .from('licenses')
        .update(licenseData)
        .eq('id', id)
        .select()
        .single();

    if (error) throw error;
    return data;
}

export async function updateLicenseStatus(id: string, status: 'active' | 'inactive' | 'expired' | 'suspended') {
    const { data, error } = await supabase
        .from('licenses')
        .update({ status })
        .eq('id', id)
        .select()
        .single();

    if (error) throw error;
    return data;
}

export async function deleteLicense(id: string) {
    const { error } = await supabase
        .from('licenses')
        .delete()
        .eq('id', id);

    if (error) throw error;
}

// ============================================
// STATISTICS FUNCTIONS
// ============================================

export async function getStatistics() {
    const user = await getUser();
    const [clientsResult, productsResult, licensesResult] = await Promise.all([
        supabase.from('clients').select('id', { count: 'exact', head: true }).eq('user_id', user?.id),
        supabase.from('products').select('id', { count: 'exact', head: true }).eq('user_id', user?.id),
        supabase.from('licenses').select('id', { count: 'exact', head: true }).eq('user_id', user?.id).eq('status', 'active'),
    ]);

    return {
        totalClients: clientsResult.count || 0,
        totalProducts: productsResult.count || 0,
        activeLicenses: licensesResult.count || 0,
    };
}

// ============================================
// SUBSCRIPTION FUNCTIONS
// ============================================

export async function getSubscriptionPlans() {
    const { data, error } = await supabase
        .from('subscription_plans')
        .select('*')
        .eq('is_active', true)
        .order('sort_order', { ascending: true });

    if (error) throw error;
    return data;
}

export async function getUserSubscription(userId: string) {
    const { data, error } = await supabase
        .from('user_subscriptions')
        .select(`
            *,
            plan:subscription_plans(*)
        `)
        .eq('user_id', userId)
        .eq('status', 'active')
        .single();

    if (error && error.code !== 'PGRST116') throw error; // PGRST116 = no rows returned
    return data;
}

export async function createUserSubscription(subscriptionData: {
    user_id: string;
    plan_id: string;
    status?: 'active' | 'cancelled' | 'expired' | 'trial';
    expires_at?: string;
    stripe_subscription_id?: string;
    stripe_customer_id?: string;
    amount_paid?: number;
}) {
    const { data, error } = await supabase
        .from('user_subscriptions')
        .insert({
            ...subscriptionData,
            status: subscriptionData.status || 'active',
        })
        .select(`
            *,
            plan:subscription_plans(*)
        `)
        .single();

    if (error) throw error;
    return data;
}

export async function updateUserSubscription(id: string, subscriptionData: {
    plan_id?: string;
    status?: 'active' | 'cancelled' | 'expired' | 'trial';
    expires_at?: string;
    cancelled_at?: string;
    stripe_subscription_id?: string;
    stripe_customer_id?: string;
    amount_paid?: number;
}) {
    const { data, error } = await supabase
        .from('user_subscriptions')
        .update(subscriptionData)
        .eq('id', id)
        .select(`
            *,
            plan:subscription_plans(*)
        `)
        .single();

    if (error) throw error;
    return data;
}

export async function cancelUserSubscription(userId: string) {
    try {
        console.log('Cancelling subscription for user:', userId);

        // Obtener la suscripción actual del usuario
        const { data: subscription, error: subError } = await supabase
            .from('user_subscriptions')
            .select('id, user_id, plan_id')
            .eq('user_id', userId)
            .eq('status', 'active')
            .single();

        console.log('Found subscription:', subscription, 'Error:', subError);

        if (subError || !subscription) {
            throw new Error('No active subscription found for this user');
        }

        // Obtener el plan Free
        const { data: freePlan, error: freePlanError } = await supabase
            .from('subscription_plans')
            .select('id')
            .eq('name', 'free')
            .limit(1)
            .single();

        console.log('Free plan:', freePlan, 'Error:', freePlanError);

        if (freePlanError || !freePlan) {
            throw new Error('Free plan not found in database');
        }

        // Actualizar la suscripción al plan Free
        const { data: updated, error: updateError } = await supabase
            .from('user_subscriptions')
            .update({
                plan_id: freePlan.id,
                status: 'active',
            })
            .eq('id', subscription.id)
            .select('*')
            .single();

        console.log('Updated subscription:', updated, 'Error:', updateError);

        if (updateError) {
            throw updateError;
        }

        return updated;
    } catch (e) {
        console.error('Error in cancelUserSubscription:', e);
        throw e;
    }
}

export async function getSubscriptionLimits(userId: string) {
    const subscription = await getUserSubscription(userId);

    if (!subscription || !subscription.plan) {
        // Sin suscripción, devolver límites por defecto muy restrictivos
        return {
            max_clients: 3,
            max_products: 2,
            max_licenses: 3,
            plan_name: 'Gratuito',
        };
    }

    return {
        max_clients: subscription.plan.max_clients,
        max_products: subscription.plan.max_products,
        max_licenses: subscription.plan.max_licenses,
        plan_name: subscription.plan.display_name,
    };
}

// ============================================
// ROLE AND PERMISSION FUNCTIONS
// ============================================

export async function getUserRole(userId: string): Promise<'superadmin' | 'staff' | 'empresa' | 'user' | null> {
    try {
        // Usar la función SQL SECURITY DEFINER para obtener el rol sin pasar por RLS
        const { data, error } = await supabase
            .rpc('get_user_role', { p_user_id: userId });

        if (error) {
            console.error('Error getting user role via RPC:', error);
            // Fallback a getProfile
            const profile = await getProfile(userId);
            return profile?.role || null;
        }
        
        return data || null;
    } catch (error) {
        console.error('Error getting user role:', error);
        return null;
    }
}

export async function isSuperAdmin(userId: string): Promise<boolean> {
    const profile = await getProfile(userId);
    return profile?.email === 'admin@softcontrol.com' || profile?.role === 'superadmin';
}

export async function getCompanySalesData(companyId?: string) {
    // Si companyId no se proporciona, obtiene datos de todas las empresas
    let query = supabase
        .from('user_subscriptions')
        .select(`
            id,
            user_id,
            plan_id,
            status,
            started_at,
            plan:subscription_plans(id, display_name, price_monthly),
            profile:profiles(id, full_name, email)
        `)
        .eq('status', 'active');

    if (companyId) {
        query = query.eq('user_id', companyId);
    }

    const { data, error } = await query.order('started_at', { ascending: false });

    if (error) {
        console.error('Error fetching company sales data:', error);
        return [];
    }
    return data || [];
}

export async function getAllCompanies() {
    const { data, error } = await supabase
        .from('profiles')
        .select('id, full_name, email, role, created_at')
        .in('role', ['user', 'empresa'])
        .order('created_at', { ascending: false });

    if (error) {
        console.error('Error fetching companies:', error);
        return [];
    }
    return data || [];
}

export async function getGlobalStatistics() {
    const [empresas, products, licenses, subscriptions] = await Promise.all([
        supabase.from('profiles').select('id', { count: 'exact', head: true }).in('role', ['user', 'empresa']),
        supabase.from('products').select('id', { count: 'exact', head: true }),
        supabase.from('licenses').select('id', { count: 'exact', head: true }).eq('status', 'active'),
        supabase.from('user_subscriptions').select('id', { count: 'exact', head: true }).eq('status', 'active'),
    ]);

    return {
        totalClients: empresas.count || 0,
        totalProducts: products.count || 0,
        activeLicenses: licenses.count || 0,
        activeSubscriptions: subscriptions.count || 0,
    };
}

export async function getCompanyDetails(companyId: string) {
    const { data, error } = await supabase
        .from('profiles')
        .select('*')
        .eq('id', companyId)
        .single();

    if (error) {
        console.error('Error fetching company details:', error);
        return null;
    }
    return data;
}

export async function getCompanyProducts(companyId: string) {
    const { data, error } = await supabase
        .from('products')
        .select('*')
        .eq('user_id', companyId)
        .order('created_at', { ascending: false });

    if (error) {
        console.error('Error fetching company products:', error);
        return [];
    }
    return data || [];
}

export async function getCompanyLicenses(companyId: string) {
    const { data, error } = await supabase
        .from('licenses')
        .select(`
            *,
            product:products(name, id)
        `)
        .eq('user_id', companyId)
        .order('created_at', { ascending: false });

    if (error) {
        console.error('Error fetching company licenses:', error);
        return [];
    }
    return data || [];
}

export async function getCompanySubscription(companyId: string) {
    const { data, error } = await supabase
        .from('user_subscriptions')
        .select(`
            *,
            plan:subscription_plans(*)
        `)
        .eq('user_id', companyId)
        .order('created_at', { ascending: false })
        .maybeSingle();

    if (error) {
        console.error('Error fetching company subscription:', error);
        return null;
    }
    return data;
}

export async function upgradeUserSubscription(userId: string, planId: string) {
    try {
        const { data, error } = await supabase.rpc('update_user_subscription', {
            p_user_id: userId,
            p_new_plan_id: planId
        });

        if (error) {
            console.error('Error upgrading subscription:', error);
            throw error;
        }

        return data;
    } catch (err) {
        console.error('Error in upgradeUserSubscription:', err);
        throw err;
    }
}

// ============================================
// STRIPE FUNCTIONS
// ============================================

export async function createStripeSession(planId: string, userId: string, userEmail: string, baseUrl: string) {
    try {
        const response = await fetch(`${baseUrl}/api/stripe/create-session`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                planId,
                userId,
                userEmail,
                successUrl: `${baseUrl}/subscriptions/success`,
                cancelUrl: `${baseUrl}/subscriptions/manage`
            })
        });

        if (!response.ok) {
            const error = await response.json();
            throw new Error(error.message || 'Error creating Stripe session');
        }

        const data = await response.json();
        return data;
    } catch (error) {
        console.error('Error creating Stripe session:', error);
        throw error;
    }
}

export async function getStripeSession(sessionId: string) {
    try {
        const response = await fetch(`/api/stripe/session/${sessionId}`);
        
        if (!response.ok) {
            const error = await response.json();
            throw new Error(error.message || 'Error fetching Stripe session');
        }

        const data = await response.json();
        return data;
    } catch (error) {
        console.error('Error fetching Stripe session:', error);
        throw error;
    }
}
