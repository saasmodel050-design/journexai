CREATE TABLE public.paddle_customers (
  customer_id text PRIMARY KEY,
  user_id uuid,
  email text NOT NULL,
  paddle_created_at timestamptz,
  last_event_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.paddle_customers TO authenticated;
GRANT ALL ON public.paddle_customers TO service_role;
ALTER TABLE public.paddle_customers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their Paddle customer record"
  ON public.paddle_customers FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE INDEX paddle_customers_user_id_idx ON public.paddle_customers (user_id);
CREATE INDEX paddle_customers_email_lower_idx ON public.paddle_customers (lower(email));

CREATE TABLE public.paddle_subscriptions (
  subscription_id text PRIMARY KEY,
  customer_id text NOT NULL REFERENCES public.paddle_customers(customer_id),
  user_id uuid,
  status text NOT NULL,
  price_id text NOT NULL,
  product_id text NOT NULL,
  billing_interval text,
  scheduled_change_action text,
  scheduled_change_at timestamptz,
  current_period_end timestamptz,
  last_event_at timestamptz NOT NULL DEFAULT now(),
  paddle_created_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.paddle_subscriptions TO authenticated;
GRANT ALL ON public.paddle_subscriptions TO service_role;
ALTER TABLE public.paddle_subscriptions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their Paddle subscription records"
  ON public.paddle_subscriptions FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE INDEX paddle_subscriptions_user_id_idx ON public.paddle_subscriptions (user_id);
CREATE INDEX paddle_subscriptions_customer_id_idx ON public.paddle_subscriptions (customer_id);
CREATE INDEX paddle_subscriptions_status_idx ON public.paddle_subscriptions (status);