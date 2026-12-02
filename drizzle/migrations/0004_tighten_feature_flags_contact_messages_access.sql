DROP POLICY IF EXISTS "flags public read" ON public.feature_flags;

REVOKE INSERT ON TABLE public.contact_messages FROM anon, authenticated;
GRANT INSERT (name, email, message) ON TABLE public.contact_messages TO anon, authenticated;

DROP POLICY IF EXISTS "anyone can submit contact message" ON public.contact_messages;
CREATE POLICY "anyone can submit contact message"
  ON public.contact_messages
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (
    char_length(btrim(name)) BETWEEN 1 AND 120
    AND char_length(btrim(email)) BETWEEN 3 AND 254
    AND email = btrim(email)
    AND email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'
    AND char_length(btrim(message)) BETWEEN 1 AND 5000
  );