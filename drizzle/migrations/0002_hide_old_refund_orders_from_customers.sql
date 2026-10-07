DROP POLICY IF EXISTS "Users can view own orders and admins all orders" ON public.orders;
CREATE POLICY "Users can view own orders and admins all orders" ON public.orders
FOR SELECT TO authenticated
USING (
  public.has_role(auth.uid(), 'admin')
  OR (
    auth.uid() = user_id
    AND NOT (
      lower(coalesce(status,'')) IN ('refund_review','cancelled','refunded','failed')
      AND created_at < now() - interval '20 days'
    )
  )
);