CREATE TABLE public.crypto_coins (
  code text PRIMARY KEY,
  display_name text NOT NULL,
  network text NOT NULL,
  needs_memo boolean NOT NULL DEFAULT false,
  enabled boolean NOT NULL DEFAULT true,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.crypto_coins TO anon, authenticated;
GRANT UPDATE ON public.crypto_coins TO authenticated;
GRANT ALL ON public.crypto_coins TO service_role;
ALTER TABLE public.crypto_coins ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read coins" ON public.crypto_coins FOR SELECT USING (true);
CREATE POLICY "Admins update coins" ON public.crypto_coins FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'admin')) WITH CHECK (public.has_role(auth.uid(),'admin'));

INSERT INTO public.crypto_coins (code, display_name, network, needs_memo, sort_order) VALUES
('usdttrc20','USDT (TRC-20)','TRON',false,10),
('usdtbsc','USDT (BEP-20)','BNB Smart Chain',false,20),
('usdtmatic','USDT (Polygon)','Polygon',false,30),
('usdterc20','USDT (ERC-20)','Ethereum',false,40),
('usdc','USDC (ERC-20)','Ethereum',false,50),
('usdcmatic','USDC (Polygon)','Polygon',false,60),
('usdcbsc','USDC (BEP-20)','BNB Smart Chain',false,70),
('btc','Bitcoin (BTC)','Bitcoin',false,80),
('eth','Ethereum (ETH)','Ethereum',false,90),
('ltc','Litecoin (LTC)','Litecoin',false,100),
('bch','Bitcoin Cash','Bitcoin Cash',false,110),
('trx','Tron (TRX)','TRON',false,120),
('dash','Dash','Dash',false,130),
('maticmainnet','Polygon (MATIC)','Polygon',false,140),
('dai','Dai','Ethereum',false,150),
('shib','Shiba Inu (ERC-20)','Ethereum',false,160),
('doge','Dogecoin','Dogecoin',false,170),
('xrp','Ripple (XRP)','XRP Ledger',true,180),
('ton','The Open Network (TON)','TON',true,190);

CREATE TABLE public.crypto_payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL,
  public_order_id text NOT NULL,
  gateway_payment_id text NOT NULL UNIQUE,
  pay_currency text NOT NULL,
  pay_amount numeric NOT NULL,
  pay_address text NOT NULL,
  payin_extra_id text,
  usd_amount numeric NOT NULL,
  user_amount numeric NOT NULL,
  user_currency text NOT NULL,
  actually_paid numeric DEFAULT 0,
  gateway_status text NOT NULL DEFAULT 'waiting',
  status text NOT NULL DEFAULT 'pending',
  status_token_hash text NOT NULL,
  expires_at timestamptz,
  partial_deadline timestamptz,
  settled_at timestamptz,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.crypto_payments TO authenticated;
GRANT ALL ON public.crypto_payments TO service_role;
ALTER TABLE public.crypto_payments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins read crypto payments" ON public.crypto_payments FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(),'admin'));

CREATE TABLE public.fx_rates_cache (
  base text PRIMARY KEY,
  rates jsonb NOT NULL,
  fetched_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.fx_rates_cache TO service_role;
ALTER TABLE public.fx_rates_cache ENABLE ROW LEVEL SECURITY;

INSERT INTO public.payment_method_settings (method_key, display_name, description, enabled, sort_order)
SELECT 'crypto','Crypto Payment','USDT, BTC, ETH and more — all countries', true, 200
WHERE NOT EXISTS (SELECT 1 FROM public.payment_method_settings WHERE method_key='crypto');

CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS pg_net;