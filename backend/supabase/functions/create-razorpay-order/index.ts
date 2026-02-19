// Supabase Edge Function: create-razorpay-order
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import * as Razorpay from 'npm:razorpay@2.9.2';

const razorpay = new Razorpay({
    key_id: Deno.env.get('RAZORPAY_KEY_ID')!,
    key_secret: Deno.env.get('RAZORPAY_KEY_SECRET')!,
});

serve(async (req) => {
    try {
        const { user_id, tier, amount } = await req.json();

        // Create Razorpay order
        const order = await razorpay.orders.create({
            amount: amount, // in paise
            currency: 'INR',
            receipt: `order_${user_id}_${Date.now()}`,
            notes: {
                user_id,
                tier,
            },
        });

        return new Response(JSON.stringify({
            order_id: order.id,
            amount: order.amount,
            currency: order.currency,
        }), {
            headers: { 'Content-Type': 'application/json' },
        });
    } catch (error) {
        return new Response(JSON.stringify({ error: error.message }), {
            status: 400,
            headers: { 'Content-Type': 'application/json' },
        });
    }
});
