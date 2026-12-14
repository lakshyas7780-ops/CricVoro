# CricVoro setup

## 1. Supabase
1. Create a free project at supabase.com.
2. SQL Editor: run `supabase/schema.sql` once.
3. Authentication > Users > Add user: your admin email and a strong password (auto-confirm).
4. SQL Editor: `insert into public.admins select id from auth.users where email = 'YOUR_ADMIN_EMAIL';`
5. Authentication > sign-in settings: turn OFF "Allow new users to sign up".
6. Run `supabase/002_launch.sql` once (required). If you earlier imported sample drafts, delete them in the admin.

## 2. Cloudflare Pages
1. Push this folder to a GitHub repository (the folder's contents at the repo root).
2. Cloudflare dashboard > Workers & Pages > Create > Pages > Connect to Git.
3. Framework preset: None. Build command: empty. Output directory: `/`.
4. Add variables (Settings > Variables and Secrets) for Production and Preview:
   - `SUPABASE_URL`: the Project URL
   - `SUPABASE_PUBLISHABLE_KEY`: the `sb_publishable_...` key. NEVER the secret or service_role key.
   - `SITE_URL`: e.g. `https://your-project.pages.dev` or your domain, no trailing slash
5. Redeploy.

Dashboard drag-and-drop does not run `functions/`. Without Git use: `npx wrangler pages deploy . --project-name cricvoro`

## 3. Automation (separate Worker; Pages cannot run cron)
1. SQL Editor: run `supabase/003_automation.sql` once (after 001/002).
2. In `automation/wrangler.toml` set `SUPABASE_URL`.
3. `npx wrangler login`, then `cd automation`, `npx wrangler secret put SUPABASE_SECRET_KEY` (the `sb_secret_...` key, stored ONLY in this Worker), then `npx wrangler deploy`.
4. In /admin > Automation: add feeds you are permitted to use, then turn Automation ON. It starts OFF.
- Schedule: edit `crons` in wrangler.toml and redeploy.
- Publishes at most 1 story per run. A story needs one official source or two different publishers.
- Other AI provider (OpenAI-compatible): secrets `LLM_API_KEY`, and vars `LLM_BASE_URL`, `LLM_MODEL`.

## Local testing
Create `.dev.vars` (never commit it) with the three variables, then `npx wrangler pages dev .`
Opening the HTML files directly still shows the demo content.

## Test checklist
- `/admin`: wrong password fails; a non-admin user is rejected; your account works; log out.
- Save a draft: not on the homepage, `/news/<slug>` is 404, not in `/sitemap.xml`.
- Publish: appears first on the homepage and opens at `/news/<slug>`. Unpublish: disappears.
- Edit, upload an image, delete.
- Publish more than 9 (homepage) or 12 (category) stories to see Load more.
- In a private window, a write with only the publishable key must fail:
  `curl -X POST "$URL/rest/v1/posts" -H "apikey: $KEY" -H "Content-Type: application/json" -d '{"slug":"x","title":"x","category":"ipl"}'`
- Check `/sitemap.xml`, `/robots.txt`, and share a story link on WhatsApp.

- Submit both forms, then check Subscribers and Messages in /admin.
- Automated local checks: `node tests/functions.mjs` and `node tests/automation.mjs`

## Limits
- The newest 500 stories are listed. Search covers title and excerpt.
- Newsletter sign-ups are stored only; nothing sends email. You need a mail service and an unsubscribe process before sending.
- Forms have only a site-wide flood limit. Add Cloudflare Turnstile if spam appears.
- Images are in a public bucket. An upload can be left behind if the browser closes mid-save.
