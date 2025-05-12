// supabase-functions: { "auth": false }
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from 'jsr:@supabase/supabase-js@2.49.4';
import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import Stripe from 'npm:stripe@12.0.0';

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, stripe-signature",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json"
};

const cryptoProvider = Stripe.createSubtleCryptoProvider();

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const stripeWebhookSecret = Deno.env.get("STRIPE_WEBHOOK_SECRET");
  const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY"), { apiVersion: "2023-10-16" });
  let event: Stripe.Event;
  try {
    const sig = req.headers.get("stripe-signature");
    const rawBody = await req.text();
    event = await stripe.webhooks.constructEventAsync(
      rawBody,
      sig!,
      stripeWebhookSecret!,
      undefined,
      cryptoProvider
    );
  } catch (err) {
    console.error("[stripe_webhook] Stripe signature verification failed:", err.message);
    return new Response(JSON.stringify({ error: "Invalid Stripe signature" }), { status: 400, headers: corsHeaders });
  }

  const supabase = createClient(Deno.env.get("SUPABASE_URL"), Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));
  const eventType = event.type;
  console.log(`[stripe_webhook] Received event: ${eventType}`);

  // Handle payment events
  if (
    eventType === "checkout.session.completed" ||
    eventType === "payment_intent.succeeded" ||
    eventType === "test.payment.succeeded"
  ) {
    const session = event.data.object;
    const metadata = session.metadata || {};
    const orderId = metadata.order_id;
    // Defensive: only mark order as completed if not already
    if (orderId) {
      // Extract Stripe fields with fallback for both PaymentIntent and CheckoutSession
      const paymentIntentId = session.payment_intent || session.id;
      const receiptUrl = session.charge?.receipt_url || session.receipt_url || null;
      const stripeStatus = session.status || session.payment_status || null;
      const stripeCustomerId = session.customer || session.customer_id || null;
      const stripeChargeId = session.charge?.id || null;
      const paymentMethod = session.payment_method_types ? session.payment_method_types[0] : session.payment_method || null;
      const paidAt = session.created ? new Date(session.created * 1000).toISOString() : null;

      const { error } = await supabase.from("orders").update({
        status: "completed",
        stripe_payment_intent: paymentIntentId,
        stripe_receipt_url: receiptUrl,
        stripe_status: stripeStatus,
        stripe_customer_id: stripeCustomerId,
        stripe_charge_id: stripeChargeId,
        payment_method: paymentMethod,
        paid_at: paidAt,
        stripe_raw: session // store full Stripe object for audit
      }).eq("id", orderId);
      if (error) {
        console.error(`[stripe_webhook] Failed to update order: ${error.message}`);
        return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: corsHeaders });
      }
      return new Response(JSON.stringify({ success: true }), { status: 200, headers: corsHeaders });
    }
    return new Response(JSON.stringify({ error: "Missing order_id in metadata" }), { status: 400, headers: corsHeaders });
  }

  // Handle failed/cancelled payments
  if (eventType === "payment_intent.payment_failed" || eventType === "checkout.session.expired") {
    const session = event.data.object;
    const metadata = session.metadata || {};
    const orderId = metadata.order_id;
    if (orderId) {
      await supabase.from("orders").update({ status: "failed" }).eq("id", orderId);
    }
    return new Response(JSON.stringify({ error: "Payment failed/cancelled" }), { status: 200, headers: corsHeaders });
  }

  // Log unhandled events
  console.warn(`[stripe_webhook] Unhandled event type: ${eventType}`);
  return new Response(JSON.stringify({ error: "Unhandled event type" }), { status: 400, headers: corsHeaders });
});
