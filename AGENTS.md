# Project Architecture Rules

- Country blog pages use the dedicated semantic `blog-*` color tokens so their dark editorial theme remains consistent and theme-safe.
- Every country-guide purchase CTA derives its destination from the guide country code as `/midasbuy/{cc}/buy/pubgm`.- Customers can't see/track cancelled, refund_review, refunded or failed orders older than 20 days: enforced in the orders SELECT RLS policy and in track-order; admins keep full access. Why: the rule is derived from created_at, so it needs no cron job and no data deletion.
