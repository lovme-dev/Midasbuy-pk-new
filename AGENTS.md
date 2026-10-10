# Project Architecture Rules

- Country blog pages use the dedicated semantic `blog-*` color tokens so their dark editorial theme remains consistent and theme-safe.
- Checkout and payment creation share the wallet package policy in the payment functions' shared module; reject ineligible wallet purchases before contacting the gateway so direct links cannot bypass checkout restrictions.
- Every country-guide purchase CTA derives its destination from the guide country code as `/midasbuy/{cc}/buy/pubgm`.- Customers can't see/track cancelled, refund_review, refunded or failed orders older than 20 days: enforced in the orders SELECT RLS policy and in track-order; admins keep full access. Why: the rule is derived from created_at, so it needs no cron job and no data deletion.
- Crypto Payment orders are settled only by the crypto-payment function after re-fetching the payment from the gateway, flipping crypto_payments out of pending atomically. Why: callbacks and the browser are never trusted, and a payment can never settle twice.
