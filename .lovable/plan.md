# Paddle fulfillment and customer portal

## Goal
Implement Paddle sandbox fulfillment, subscription mirroring, access decisions, and a signed-in customer portal in Journex Ai. Keep all Paddle API credentials and webhook verification server-side.

## Build
- Add additive database tables for Paddle customers and subscriptions, including the authenticated Journex user mapping, Paddle IDs, billing status, price/product IDs, scheduled change details, and event timestamps. Apply authenticated owner-read policies and service-role writes. Reuse the existing webhook audit table with Paddle-specific provider IDs; do not modify or delete existing Whop/customer/payment history.
- Add a Paddle webhook Edge Function using the official Paddle SDK. Read the raw body as text, verify `paddle-signature` with the notification signing secret before parsing or acting, then dispatch typed handlers for subscription created/updated/canceled, customer created/updated, and transaction completed. Upsert by Paddle entity IDs and reject stale out-of-order updates. Persist event IDs for idempotent retries; acknowledge unsupported event types only after signature verification.
- Add a server-side subscription access helper and mirror qualifying Paddle access into Journex plan state without opening browser write access to protected billing fields. Respect the user's answer for paused/past-due behavior; scheduled cancellation/pause alone will not remove access.
- Add an authenticated Edge Function for portal sessions. Validate the signed-in user first, resolve Paddle customer/subscription IDs from server-side records only, then create a short-lived Paddle-hosted portal URL with the SDK. Add a Billing action to the existing signed-in Settings screen that redirects to the returned URL.
- Add an `.env.example` documenting `PADDLE_API_KEY`, `PADDLE_WEBHOOK_SECRET`, and `PADDLE_ENVIRONMENT=sandbox`; store actual credentials only as Lovable Cloud secrets. Register server functions with safe JWT settings, add focused tests, and record the architecture decision in `AGENTS.md`.

## External setup and checkout choice
- No Paddle sandbox MCP or project connection is available. The webhook endpoint will be built first; the user must create a notification destination under Paddle **Events → Notifications** and enter its notification signing secret through the secure form. The sandbox API key is also required for portal sessions.
- The current app checkout is Whop, not Paddle. Leave existing checkout routing unchanged until the user chooses whether Paddle replaces Whop or runs alongside it; never remove existing Paddle/Whop records or external entities.
- The plan uses the existing Free/Pro account structure and monthly/yearly billing; it does not create products, prices, notification destinations, or perform sandbox transactions.

## Verification
- Test signature-first handling, event ID idempotency, stale event rejection, and the agreed access rules.
- Verify only from a successfully configured Paddle sandbox after the user supplies the required API and notification secrets; no real or external sandbox event will be simulated without permission.
