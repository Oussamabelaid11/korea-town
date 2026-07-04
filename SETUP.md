# Korea Town — Supabase setup checklist

## A. In the Supabase dashboard (do these once)

1. Create a free project at [supabase.com](https://supabase.com).
2. **Settings → API** → copy the **Project URL** and the **anon public** key.
3. **SQL Editor** → New query → paste the entire contents of [`schema.sql`](schema.sql) → Run.
   This creates the `products` table, the `staff_profiles` table, the audit trigger,
   all Row Level Security policies, the `product-images` storage bucket + its policies,
   and enables realtime on `products`.
4. **Authentication → Providers → Email** → turn **off** "Allow new users to sign up".
   This is important: without it, anyone could create their own account and — because
   any `authenticated` user can write products — get edit access to your catalogue.
5. **Authentication → Users → Invite user** → repeat once per staff member. They'll get
   an email to set their password.
6. For each invited staff member: open their user row to copy their **User UID**, then
   in the SQL Editor run (one row per person):
   ```sql
   insert into staff_profiles (id, display_name) values ('<uid>', 'Their Name');
   ```
7. Copy your Project URL + anon key into `config.js` (copy it from `config.example.js`
   if it doesn't exist yet) — or send them to me and I'll do it.

## B. Code side (already done once the migration commit lands)

- `config.js` holds your Project URL + anon key. It's safe to commit — the anon key
  only allows what the RLS policies in `schema.sql` allow (public read, staff-only write).
- Open `admin.html`, sign in with an invited staff email/password.
- Click **"Importer le catalogue existant"** once to copy the ~30 existing products from
  `products.js` into the database. Safe to click more than once (it upserts by id).
- Check the storefront (`index.html`) shows all products and the cart/WhatsApp checkout
  still work.
- Once confirmed, `products.js` and the import button get deleted in a follow-up commit.

## Known limitation

Product categories are constrained to `sauces`, `riz`, `sushi`, `epicerie` at the database
level (a `check` constraint). Adding a new category later needs a small SQL migration —
ask and I'll write it when you need it.
