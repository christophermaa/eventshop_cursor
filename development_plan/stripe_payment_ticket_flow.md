# Stripe Payment & Ticket Generation Flow — Development Plan

_Last updated: 2025-05-09_

## Objective
Ensure that tickets are securely and reliably generated **only after** Stripe payment is confirmed, using best practices for Stripe, Flutter, and Supabase integration.

---

## 1. Review & Document Current Implementation
### Step 1: Mapping the Current Payment & Ticket Generation Flow

#### 1. Where is payment confirmation handled?
- **Client (Flutter, BLoC):**
  - `CheckoutBloc` manages payment initiation and receives payment results.
  - After payment, emits success/failure to the UI.
- **Backend (Supabase Edge Functions):**
  - `create_payment_intent.ts`: Creates PaymentIntent (called by client).
  - `create_tickets_after_payment.ts`: Triggered by Stripe webhook events (`payment_intent.succeeded`, etc.) to securely generate tickets.

#### 2. How is ticket generation triggered?
- **Production Flow:**
  - Ticket generation is triggered exclusively by the webhook Edge Function (`create_tickets_after_payment.ts`) after Stripe confirms payment.
  - The Edge Function reads metadata (user ID, order ID, cart items) from the Stripe event and creates tickets in Supabase.
  - The frontend should poll or listen for ticket/order status after payment, not create tickets directly.
- **Test/Mock Flow:**
  - The BLoC’s `_onMockPaymentConfirmed` event can trigger ticket creation directly via an Edge Function (for testing only).

#### 3. Are there any direct client-to-ticket creation paths?
- **Production:**
  - No direct client-to-ticket creation after payment. Ticket creation is handled by the webhook-triggered Edge Function.
- **Testing/Mock:**
  - The client can call ticket creation directly (for mock/test only). This is not used in production.

---

#### Flow Diagram

```mermaid
flowchart TD
    A[User initiates checkout in Flutter] --> B[BLoC creates order in Supabase (pending)]
    B --> C[BLoC calls Edge Function to create Stripe PaymentIntent]
    C --> D[Stripe Payment Sheet is shown to user]
    D --> E[User completes payment]
    E --> F[Stripe triggers webhook (Edge Function) on payment_intent.succeeded]
    F --> G[Edge Function verifies event, generates tickets in Supabase]
    G --> H[Frontend polls/queries order/ticket status for confirmation]
    H --> I[User sees ticket(s) in UI when available]
```

---

**Summary:**
- The production flow is secure: ticket creation only happens after Stripe payment confirmation via webhook.
- The frontend should never create tickets directly after payment (except in mock/test mode).
- Next: Audit frontend polling/status logic and ensure best practices are followed.

---

## Frontend: Polling for Ticket Confirmation & User Feedback

### Actionable Next Steps

**1. Implement Order/Ticket Status Polling After Payment**
- After client-side payment confirmation, do NOT immediately show ticket success.
- Enter a "Waiting for ticket confirmation…" state in the UI.
- Poll the order/ticket status from Supabase using the order ID, e.g. every 2 seconds for up to 30 seconds (configurable).
- Success: When the order status is updated to `completed` and tickets exist, emit success and show tickets.
- Failure: If polling times out or fails, show a clear error and allow retry.

**2. UI/UX Improvements**
- Show a Material 3 loading indicator and clear messaging: "Finalizing your tickets…"
- Use SnackBars for success/failure feedback.
- Ensure all states are accessible and visually distinct.

**3. BLoC/Repository Responsibilities**
- BLoC:
  - Add states: `WaitingForTicketConfirmation`, `TicketConfirmationSuccess`, `TicketConfirmationFailure`.
  - Trigger polling after payment confirmation.
- Repository:
  - Add method to fetch/poll order/ticket status by order ID.

**4. Testing**
- Test slow/failed webhook scenarios.
- Test error and timeout handling.
- Confirm user never sees tickets until they are actually created in the backend.

**Polling Recommendation:**
- Start with polling every 2 seconds for up to 30 seconds (or until confirmed).
- Optionally, upgrade to Supabase Realtime subscription if you want instant updates in the future.

---

- **Identify gaps** or insecure flows (e.g., tickets created before payment is truly confirmed).

## 2. Implement/Update Stripe Webhook (Supabase Edge Function)

### **Diagnosis & Actionable Steps**

#### **A. Webhook Endpoint Deployment & Stripe Dashboard Configuration**

---

## 2A. RECOMMENDED: Split Webhook Handling and Ticket Creation (Best Practice Architecture)

### **Rationale**
- Stripe and industry best practices recommend keeping webhook handlers fast, minimal, and idempotent.
- Decoupling payment/order status updates from ticket creation improves reliability, auditability, and error recovery.
- Ticket creation should only occur after payment is securely confirmed and the order status is atomically updated in the backend.

### **New Architecture Overview**
1. **Edge Function #1: `stripe_webhook.ts`**
   - Handles all Stripe webhook events.
   - Verifies signature, parses event, and updates order/payment status and logs Stripe data.
   - Does **not** create tickets directly.
2. **Supabase DB Trigger (Recommended) or Edge Function #2: `create_tickets_on_order_complete.ts`**
   - Listens for order status changes to `completed` (paid).
   - When triggered, creates tickets and fulfillment records atomically.
   - Ensures idempotency and reliability.

### **Step-by-Step Implementation Plan**

**Step 1: Create a new Edge Function `stripe_webhook.ts`**
- Handles all Stripe webhook events.
- Verifies signature using `Stripe.createSubtleCryptoProvider()`.
- Updates order/payment status and logs all relevant Stripe/payment details.
- Never creates tickets directly.

**Step 2: Implement a Supabase Database Trigger for Ticket Creation**
- Create a Postgres trigger on the `orders` table.
- When an order's status transitions to `completed`, call a Postgres function to:
  - Create tickets for the order (using order/cart metadata).
  - Ensure idempotency (no duplicate tickets for same order).
  - Log errors for monitoring.
- Alternatively, use a second Edge Function if business logic is too complex for SQL.

**Step 3: Refactor Old Edge Function**
- Remove ticket creation logic from the old webhook handler.
- Ensure all fulfillment logic is in the DB trigger or new function.

**Step 4: Update Documentation & Monitor**
- Document the new flow for all developers.
- Set up monitoring/alerting for both webhook and ticket creation failures.

### **Benefits**
- Webhook handler is fast, reliable, and secure.
- Ticket creation is atomic and retryable.
- Easier to audit payment/order/ticket lifecycle.
- Follows Stripe, marketplace, and event ticketing best practices.

---

- [ ] **Verify Edge Function is deployed and accessible** at the correct endpoint (e.g., `/functions/v1/create_tickets_after_payment`).
- [ ] **Check Stripe Dashboard > Developers > Webhooks:**
    - The webhook URL matches your deployed Edge Function endpoint.
    - The webhook is enabled and not disabled due to errors.
    - The correct events are selected: `payment_intent.succeeded`, `payment_intent.payment_failed`, `checkout.session.completed`, etc.
- [ ] **Test the endpoint manually** (e.g., with Stripe CLI or curl) to confirm it receives POST requests.

#### **B. Secure Webhook Signature Verification**
- [ ] **Ensure the Edge Function verifies the Stripe webhook signature** using the `STRIPE_WEBHOOK_SECRET` (never hardcoded; use Supabase secrets manager).
- [ ] **Reject any requests with invalid or missing signatures.**
- [ ] **Log signature verification failures** for debugging.

#### **C. Payment Event Handling Logic**
- [ ] **On `payment_intent.succeeded` or `checkout.session.completed`:**
    - Parse event, extract metadata (user ID, order ID, items).
    - Trigger ticket and/or order creation in Supabase.
    - Update order status to `completed`.
- [ ] **On `payment_intent.payment_failed` or cancellation:**
    - Update order status to `failed` or `cancelled`.
    - Do NOT create tickets.
- [ ] **Handle duplicate or out-of-order webhook events** defensively (idempotency).

#### **D. Logging & Debugging**
- [ ] **Log all received events (with minimal sensitive data).**
- [ ] **Log all errors, including DB failures, signature failures, missing metadata, etc.**
- [ ] **Monitor logs via Supabase dashboard or CLI for troubleshooting.**

#### **E. Best Practices & Security**
- [ ] **Never expose Stripe secret or webhook keys to the frontend.**
- [ ] **Use environment variables/Supabase secrets for all sensitive config.**
- [ ] **Keep Stripe API version up to date and match in both dashboard and code.**

#### **F. Troubleshooting Checklist**
- [ ] If no webhooks are received:
    - Confirm endpoint is deployed and public.
    - Check Stripe dashboard for delivery attempts and error logs.
    - Test with Stripe CLI: `stripe listen --forward-to <your-endpoint>`
- [ ] If signature verification fails:
    - Double-check webhook secret in Supabase secrets matches Stripe dashboard.
    - Log and inspect the `Stripe-Signature` header and payload.
- [ ] If tickets/orders are not created after payment:
    - Check logs for event handling errors.
    - Confirm event type and metadata are parsed correctly.
    - Manually trigger event payload to test handler logic.

---

## 3. Refactor Frontend Logic (Flutter)
- **Remove any direct ticket creation after payment on the client.**
- **After payment submission:**
  - Show a loading/processing state.
  - Poll (or subscribe) to the order/ticket status from Supabase (e.g., via order ID).
  - When ticket/order is confirmed (created by webhook), show success UI and ticket details.
  - On error/failure, show user-friendly error message and allow retry.
- **Use BLoC** for all state management.

## 4. Repository & BLoC Updates
- **Repositories** should:
  - Only call secure endpoints (never create tickets directly from the client).
  - Expose methods to check order/ticket status.
- **BLoC** should:
  - Emit clear states for: payment in progress, waiting for confirmation, success, failure.
  - Handle errors gracefully (network, payment, webhook issues).

## 5. Testing & QA
- **Test the full flow:**
  - Payment success → webhook triggers ticket → frontend receives confirmation.
  - Payment failure/cancellation → no ticket generated.
  - Edge cases: webhook fails, network errors, double payments, etc.
- **Manual and automated tests** for all flows.

## 6. Documentation & Maintenance
- **Document** the final flow in code comments and project docs.
- **Note** any Stripe/Supabase API version dependencies.
- **Outline** how to update the flow if APIs change in the future.

---

## References
- [Stripe Payment Intents API](https://docs.stripe.com/payments/payment-intents)
- [Stripe Payment Element Best Practices](https://docs.stripe.com/payments/payment-element/best-practices)
- [Handling Stripe Webhooks with Supabase Edge Functions](https://supabase.com/docs/guides/functions/examples/stripe-webhooks)
- [TravelShop Project Memories & Coding Guidelines]

---

**Next Steps:**
- [ ] Complete step 1: Review and document the current implementation in `lib/features/checkout` and related backend code.
- [ ] Proceed step-by-step as outlined above, updating this plan as work progresses.
