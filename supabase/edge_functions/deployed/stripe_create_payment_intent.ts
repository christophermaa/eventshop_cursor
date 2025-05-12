// Supabase Edge Function: create-payment-intent
// Creates a Stripe PaymentIntent for the given order and cart, returning a client_secret for native in-app payments using flutter_stripe.
// Stripe secret key and webhook secret must be configured in Supabase secrets.

// Setup type definitions for built-in Supabase Runtime APIs
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import Stripe from 'npm:stripe@12.0.0';
import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
// This is needed in order to use the Web Crypto API in Deno.
const cryptoProvider = Stripe.createSubtleCryptoProvider();
// Helper: Parse JSON body safely
async function parseJsonBody(req) {
  try {
    return await req.json();
  } catch  {
    return null;
  }
}
serve(async (req) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response(null, {
      status: 204,
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
      }
    });
  }
  // 1. Parse and validate input
  const body = await parseJsonBody(req);
  if (!body) {
    return new Response(JSON.stringify({
      error: 'Invalid JSON body'
    }), {
      status: 400
    });
  }
  const { order_id, trip_id, items } = body;
  if (!order_id || !items || !Array.isArray(items)) {
    return new Response(JSON.stringify({
      error: 'Missing required fields'
    }), {
      status: 400
    });
  }
  // 2. Stripe setup (secret key from environment)
  const stripeSecret = Deno.env.get('STRIPE_SECRET_KEY');
  const stripe = new Stripe(stripeSecret, {
    apiVersion: '2024-11-20'
  });
  if (!stripeSecret) {
    return new Response(JSON.stringify({
      error: 'Stripe secret key not configured'
    }), {
      status: 500
    });
  }
  // 3. Calculate total amount (in cents)
  let totalAmount = 0;
  for (const item of items) {
    if (!item.name || typeof item.quantity !== 'number' || typeof item.unitPriceCents !== 'number') {
      return new Response(JSON.stringify({
        error: 'Invalid item format'
      }), {
        status: 400
      });
    }
    totalAmount += item.unitPriceCents * item.quantity;
  }
  // 4. Create Stripe PaymentIntent
  try {
    const paymentIntent = await stripe.paymentIntents.create({
      amount: totalAmount,
      currency: 'eur',
      metadata: {
        order_id: order_id,
        trip_id: trip_id ?? ''
      },
      payment_method_types: ['card'],
      // Optionally, you can set 'automatic_payment_methods: { enabled: true }' for more payment methods
    });
    return new Response(JSON.stringify({
      clientSecret: paymentIntent.client_secret
    }), {
      headers: {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
      }
    });
  } catch (err) {
    return new Response(JSON.stringify({
      error: 'Stripe error: ' + (err?.message || err)
    }), {
      status: 500,
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
      }
    });
  }
});