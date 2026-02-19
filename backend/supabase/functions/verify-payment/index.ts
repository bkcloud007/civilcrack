// Supabase Edge Function: verify-payment
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { createHmac } from 'https://deno.land/std@0.168.0/node/crypto.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const supabase = createClient(supabaseUrl, supabaseKey);

serve(async (req) => {
    try {
        const { razorpay_payment_id, razorpay_order_id, razorpay_signature } =
            await req.json();

        // Verify signature
        const body = razorpay_order_id + '|' + razorpay_payment_id;
        const expectedSignature = createHmac('sha256', Deno.env.get('RAZORPAY_KEY_SECRET')!)
            .update(body)
            .digest('hex');

        if (expectedSignature !== razorpay_signature) {
            return new Response(JSON.stringify({ error: 'Invalid signature' }), {
                status: 400,
                headers: { 'Content-Type': 'application/json' },
            });
        }

        // Fetch order details to get user_id and tier
        const orderResponse = await fetch(
            `https://api.razorpay.com/v1/orders/${razorpay_order_id}`,
            {
                headers: {
                    'Authorization': `Basic ${btoa(Deno.env.get('RAZORPAY_KEY_ID')! + ':')}`,
                },
            }
        );

        const order = await orderResponse.json();
        const userId = order.notes.user_id;
        const tier = order.notes.tier;

        // Calculate subscription dates
        const startsAt = new Date();
        const expiresAt = new Date();
        expiresAt.setMonth(expiresAt.getMonth() + 1); // 1 month subscription

        // Create subscription record
        await supabase.from('subscriptions').insert({
            user_id: userId,
            tier: tier,
            razorpay_order_id: razorpay_order_id,
            razorpay_payment_id: razorpay_payment_id,
            amount: order.amount / 100, // Convert paise to rupees
            currency: order.currency,
            status: 'active',
            starts_at: startsAt.toISOString(),
            expires_at: expiresAt.toISOString(),
            auto_renew: true,
        });

        // Update user's subscription tier
        await supabase.from('users').update({
            subscription_tier: tier,
            subscription_expires_at: expiresAt.toISOString(),
        }).eq('id', userId);

        // Record payment history
        await supabase.from('payment_history').insert({
            user_id: userId,
            razorpay_payment_id: razorpay_payment_id,
            amount: order.amount / 100,
            currency: order.currency,
            status: 'success',
            method: 'razorpay',
        });

        return new Response(JSON.stringify({ success: true }), {
            headers: { 'Content-Type': 'application/json' },
        });
    } catch (error) {
        return new Response(JSON.stringify({ error: error.message }), {
            status: 400,
            headers: { 'Content-Type': 'application/json' },
        });
    }
});
