# Stripe & Flutter Live Testing Integration Plan

This plan outlines best-practice steps for integrating and live-testing Stripe payments in a Flutter + Supabase app, using the latest recommendations from Stripe, Flutter, and Supabase. The approach ensures security, maintainability, and a mobile-friendly UX.

---

## 1. **Overview & Best Practices**
- **Never test with real cards in live mode.** Use Stripe's test mode and test card numbers.
- **Use Supabase Edge Functions** for secure, server-side Stripe operations (e.g., session creation, webhook handling).
- **Separate environments:** Use Stripe's test/live API keys and Supabase's dev/prod projects.
- **Mobile-friendly:** Use Stripe Checkout (webview/redirect) for MVP; consider PaymentSheet for advanced native UX.
- **Secure secrets:** Keep Stripe secret keys in Supabase Edge Function secrets, never in Flutter code.

---

## 2. **Setup Steps**

### 2.1. **Stripe Account & API Keys**
- Create a Stripe account at [dashboard.stripe.com](https://dashboard.stripe.com/).
- Obtain **test** and **live** API keys from the Developers > API Keys section.
- Add webhook endpoints for payment events (see below).

### 2.2. **Supabase Project**
- Set up a Supabase project for dev/testing.
- Enable Row Level Security (RLS) on all tables.

### 2.3. **Flutter Packages**
- Use [`supabase_flutter`](https://pub.dev/packages/supabase_flutter) for backend/auth.
- Use [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) for state management.
- Use [`url_launcher`](https://pub.dev/packages/url_launcher) or [`webview_flutter`](https://pub.dev/packages/webview_flutter) to open Stripe Checkout links.
- (Optional, advanced) Use [`flutter_stripe`](https://pub.dev/packages/flutter_stripe) for native PaymentSheet.

---

## 3. **Integration Flow**

### 3.1. **Client (Flutter) Flow**
1. **User initiates checkout** (e.g., books trip/ticket).
2. **Flutter calls Supabase Edge Function** to create a Stripe Checkout Session (POST with cart/order info).
3. **Edge Function returns Checkout URL**.
4. **Flutter opens Checkout URL** in a browser or webview.
5. **User completes payment** in Stripe Checkout.
6. **Stripe calls webhook** (to Edge Function) on payment success/failure.
7. **Edge Function updates Supabase DB** (e.g., marks ticket as paid/issued).
8. **Flutter listens for DB changes** (optional: poll or use Supabase Realtime) and updates UI.

### 3.2. **Edge Function Responsibilities**
- Validate cart/order and user authentication.

---

### 3.3. **Detailed Client-Side Integration Plan (Flutter Checkout Flow)**

#### **Current Structure Reference**
- **CartDrawer** (`lib/features/checkout/presentation/cart_drawer.dart`):
  - Displays cart items, allows quantity changes, and provides a "Proceed to Checkout" button.
  - On tap, navigates to `/checkout` route.
- **CheckoutScreen** (`lib/features/checkout/presentation/checkout_screen.dart`):
  - Displays checkout summary and payment options (currently mock/test payment sheet).
  - Uses `CheckoutBloc` for state management.

#### **Steps to Integrate Stripe Checkout (Live/Test):**

1. **Prepare Order Data**
   - When user taps "Proceed to Checkout", collect cart items and user info (already handled in `CheckoutBloc` state).

2. **Create Order in Supabase**
   - Call `CheckoutRepository.createOrder()` to create an order row in Supabase (already present).
   - Use the returned `orderId` for the Stripe session.

3. **Call Edge Function to Create Stripe Session**
   - Add a method in `CheckoutRepository` (already present: `createStripeCheckoutSession`) to POST order/cart info to your Supabase Edge Function.
   - The Edge Function returns a Stripe Checkout URL.

4. **Open Stripe Checkout URL**
   - In `CheckoutScreen`, after receiving the URL, use `url_launcher` (preferred for mobile) or `webview_flutter` to open the Stripe Checkout page.
   - Block further UI interaction until payment completes/cancels.

5. **Handle Payment Completion**
   - After payment, Stripe redirects to your `success_url` or `cancel_url` (set in the Edge Function).
   - On web: You can listen for a redirect and close the webview or browser tab.
   - On mobile: Use a custom URL scheme or deep link to return to the app, or instruct the user to return manually.

6. **Update UI After Payment**
   - Stripe will call your webhook/Edge Function to confirm payment and update the order/ticket status in Supabase.
   - In Flutter, poll the order status or use Supabase Realtime to listen for changes.
   - When payment is confirmed, show a success screen and clear the cart.

7. **Error Handling & UX**
   - Show clear error messages if the session creation or payment fails.
   - Disable the checkout button while processing.
   - Ensure the UI is responsive and accessible for all device sizes.

#### **Required Code Changes**
- **CartDrawer:**
  - No major changes needed; ensure "Proceed to Checkout" triggers the new Stripe flow.
- **CheckoutScreen:**
  - Replace/mock payment sheet logic with the Stripe Checkout flow:
    - On confirm, call Edge Function for session, open URL, handle return.
- **CheckoutBloc/Repository:**
  - Ensure events and methods are in place for creating orders, calling Edge Function, and handling payment results.
- **Deep Linking (Optional for Mobile):**
  - Configure deep links or custom URL schemes for a seamless return from Stripe Checkout.
- **Testing:**
  - Use Stripe test cards and test mode for all development.

#### **Best Practices**
- Always validate cart and user server-side before creating a session.
- Never expose Stripe secret keys or sensitive logic in Flutter code.
- Use clear loading and error states in the UI.
- Log all payment attempts for troubleshooting and audits.

---

For code samples or further implementation details, see the sample Edge Function above or request a specific example for any of the steps.
- Create Stripe Checkout Session (using Stripe secret key from Edge Function secrets).
- Return checkout URL to client.
- Handle Stripe webhook events (e.g., `checkout.session.completed`).
- Update Supabase DB securely (e.g., issue ticket, update order status).
- Never expose secret keys to the client.

---

## 4. **Testing with Stripe**

### 4.1. **Test Mode**
- Use Stripe test API keys and [test card numbers](https://docs.stripe.com/testing) (e.g., `4242 4242 4242 4242`).
- Simulate different outcomes (success, failure, 3D Secure) using Stripe's [test cards and scenarios](https://docs.stripe.com/testing-use-cases).
- Never use real card details in test mode.

### 4.2. **Sandboxes & Webhooks**
- Use Stripe's [Sandboxes](https://docs.stripe.com/sandboxes) for isolated testing.
- Register webhook endpoints (in test mode) to your Edge Function URL.
- Test webhook event flows using Stripe CLI or dashboard replay.

### 4.3. **Go Live Checklist**
- Switch to live API keys and update Edge Function secrets.
- Add production webhook endpoints in Stripe dashboard.
- Test with real cards only in live mode after full test coverage.

---

## 5. **Security Considerations**
- **Never store or expose Stripe secret keys in Flutter or public repos.**
- **Validate all data** server-side before creating a session or fulfilling an order.
- **Verify webhook signatures** in Edge Functions using Stripe's signing secret.
- **Enforce RLS** so users only see their own orders/tickets.
- **Log and monitor** all payment-related events for audit/security.

---

## 6. **Sample Edge Function (TypeScript/Deno)**
```ts
// index.ts (Supabase Edge Function)
import Stripe from 'stripe';
Deno.serve(async (req) => {
  const { user, cart } = await req.json();
  const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY'), { apiVersion: '2023-10-16' });
  // Validate cart/user here...
  const session = await stripe.checkout.sessions.create({
    payment_method_types: ['card'],
    line_items: cart.map(item => ({
      price_data: {
        currency: 'eur',
        product_data: { name: item.name },
        unit_amount: item.amount,
      },
      quantity: item.quantity,
    })),
    mode: 'payment',
    success_url: 'https://your-app.com/success',
    cancel_url: 'https://your-app.com/cancel',
    metadata: { user_id: user.id },
  });
  return new Response(JSON.stringify({ url: session.url }), { headers: { 'Content-Type': 'application/json' } });
});
```

---

## 7. **References & Further Reading**
- [Stripe Testing Documentation](https://docs.stripe.com/testing)
- [Stripe Sandboxes](https://docs.stripe.com/sandboxes)
- [Supabase Edge Functions](https://supabase.com/docs/guides/functions)
- [Flutter Stripe Integration](https://pub.dev/packages/flutter_stripe)
- [Stripe Checkout](https://stripe.com/docs/checkout/quickstart)

---

## 8. **Summary Checklist**
- [ ] Use Stripe test mode and test cards for all dev/testing
- [ ] Use Edge Functions for server-side Stripe operations
- [ ] Never expose Stripe secret keys to the client
- [ ] Register and test webhooks for payment events
- [ ] Switch to live keys and endpoints for production
- [ ] Perform end-to-end tests on both mobile and web
- [ ] Monitor and log all payment events

---

This plan ensures a secure, maintainable, and mobile-friendly Stripe integration for your Flutter + Supabase app. For implementation help, see the references above or request code samples for specific steps.
