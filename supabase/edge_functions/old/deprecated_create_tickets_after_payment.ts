// supabase-functions: { "auth": false }
// Setup type definitions for built-in Supabase Runtime APIs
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
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  // --- Stripe webhook signature verification (Deno-compatible) ---
  const stripeWebhookSecret = Deno.env.get("STRIPE_WEBHOOK_SECRET");
  const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY"), { apiVersion: "2023-10-16" });
  let event;
  try {
    const sig = req.headers.get("stripe-signature");
    const rawBody = await req.text();
    event = await stripe.webhooks.constructEventAsync(
      rawBody,
      sig,
      stripeWebhookSecret,
      undefined,
      cryptoProvider
    );
  } catch (err) {
    console.error("[EdgeFunction] Stripe signature verification failed:", err.message);
    return new Response(JSON.stringify({ error: "Invalid Stripe signature" }), { status: 400, headers: corsHeaders });
  }

  // --- Event handling ---
  const supabase = createClient(Deno.env.get("SUPABASE_URL"), Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));
  const eventType = event.type;
  console.log(`[EdgeFunction] Received event: ${eventType}`);

  // Helper: update order status
  async function updateOrderStatus(orderId, status) {
    if (!orderId) return;
    const { error } = await supabase.from("orders").update({ status }).eq("id", orderId);
    if (error) console.error(`[EdgeFunction] Failed to update order status: ${error.message}`);
  }

  if (
    eventType === "checkout.session.completed" ||
    eventType === "payment_intent.succeeded" ||
    eventType === "test.payment.succeeded"
  ) {
    // --- Extract metadata ---
    const session = event.data.object;
    const metadata = session.metadata || {};
    const userId = metadata.user_id;
    const orderId = metadata.order_id;
    type CartItem = { id: string; isAddon: boolean; quantity: number; parentTripId?: string };
    let items: CartItem[] = [];
    try {
      items = typeof metadata.items === "string"
        ? (JSON.parse(metadata.items) as CartItem[])
        : (metadata.items as CartItem[]);
    } catch  {
      await updateOrderStatus(orderId, "failed");
      return new Response(JSON.stringify({ error: "Invalid items JSON" }), { status: 400, headers: corsHeaders });
    }
    if (!userId || !orderId || !Array.isArray(items) || items.length === 0) {
      await updateOrderStatus(orderId, "failed");
      return new Response(JSON.stringify({ error: "Missing or invalid ticket data" }), { status: 400, headers: corsHeaders });
    }

    // --- Idempotency: check if tickets already exist for this order ---
    const { data: existingTickets, error: ticketQueryError } = await supabase
      .from("tickets").select("id").eq("order_id", orderId).limit(1);
    if (ticketQueryError) {
      console.error("[EdgeFunction] Ticket query error:", ticketQueryError.message);
      return new Response(JSON.stringify({ error: ticketQueryError.message }), { status: 500, headers: corsHeaders });
    }
    if (existingTickets && existingTickets.length > 0) {
      console.log(`[EdgeFunction] Tickets already exist for order_id=${orderId}, skipping creation.`);
      await updateOrderStatus(orderId, "completed");
      return new Response(JSON.stringify({ success: true, idempotent: true }), { status: 200, headers: corsHeaders });
    }

    // --- Ticket creation logic ---
    const baseTrips = items.filter((item: CartItem) => !item.isAddon);
    const addOns = items.filter((item: CartItem) => item.isAddon);
    try {
      for (const trip of baseTrips) {
        for (let i = 0; i < (trip.quantity || 1); i++) {
          const qrCode = crypto.randomUUID();
          const { data: ticket, error: ticketError } = await supabase.from("tickets").insert({
            order_id: orderId,
            user_id: userId,
            trip_id: trip.id,
            qr_code_data: qrCode,
            status: "valid"
          }).select().single();
          if (ticketError) throw new Error(ticketError.message);
          const tripAddons = addOns.filter((addon: CartItem) => addon.parentTripId === trip.id);
          for (const addon of tripAddons) {
            const { error: addonError } = await supabase.from("ticket_addons").insert({
              ticket_id: ticket.id,
              addon_id: addon.id,
              quantity: addon.quantity || 1
            });
            if (addonError) throw new Error(addonError.message);
          }
        }
      }
      await updateOrderStatus(orderId, "completed");
      return new Response(JSON.stringify({ success: true }), { status: 200, headers: corsHeaders });
    } catch (err) {
      console.error("[EdgeFunction] Ticket/addon creation error:", err.message);
      await updateOrderStatus(orderId, "failed");
      return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: corsHeaders });
    }
  }

  // --- Handle failed/cancelled payments ---
  if (eventType === "payment_intent.payment_failed" || eventType === "checkout.session.expired") {
    const session = event.data.object;
    const metadata = session.metadata || {};
    const orderId = metadata.order_id;
    await updateOrderStatus(orderId, "failed");
    return new Response(JSON.stringify({ error: "Payment failed/cancelled" }), { status: 200, headers: corsHeaders });
  }

  // --- Unhandled event ---
  console.warn(`[EdgeFunction] Unhandled event type: ${eventType}`);
  return new Response(JSON.stringify({ error: "Unhandled event type" }), { status: 400, headers: corsHeaders });
});
