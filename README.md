# Crossway Members Portal

A separate, members-only web portal for Crossway. Built with React, TypeScript, Vite and Supabase. The public church website remains in its own repository.

## Features in this starter

- Email/password sign in and member registration
- New accounts start as `pending` and cannot enter the portal until approved
- Member dashboard and community feed
- Upcoming events list
- Ministry team sign-up / leave
- Admin member approval screen (supports multiple admins)
- Responsive desktop and mobile layout
- Supabase Row Level Security policies
- GitHub Actions deployment to GitHub Pages

## 1. Create the GitHub repository

Create a new repository named **`crossway-members-portal`**. Upload all files from this project, including the hidden `.github` folder, and push to the `main` branch.

## 2. Create and configure Supabase

1. Create a Supabase project at https://supabase.com.
2. Open **SQL Editor** and run the complete `supabase/schema.sql` script.
3. In **Project Settings → API**, copy the Project URL and the anon/publishable key. Never use the `service_role` key in this frontend.
4. In **Authentication → URL Configuration**, set the Site URL to your GitHub Pages URL, for example `https://YOUR-GITHUB-USERNAME.github.io/crossway-members-portal/`. Add that URL to the Redirect URLs list as well.
5. For initial testing, you may disable email confirmation in Authentication settings. For a live church portal, configure email/SMTP and keep email confirmation enabled.

## 3. Add GitHub Actions secrets

In the new repository, open **Settings → Secrets and variables → Actions → New repository secret** and add:

- `VITE_SUPABASE_URL` = your Supabase Project URL
- `VITE_SUPABASE_ANON_KEY` = your Supabase anon/publishable key

The anon/publishable key is intended for browser use. Database security is enforced by RLS. Never add the Supabase service-role key to GitHub Pages or this repository.

## 4. Enable GitHub Pages

Open **Settings → Pages**, choose **GitHub Actions** as the build and deployment source. Push to `main`; the workflow builds and publishes the portal.

The Vite base path is configured for a repository named `crossway-members-portal`. If you choose a different repository name, update `base` in `vite.config.ts` to `'/YOUR-REPOSITORY-NAME/'`.

## 5. Create the first administrator

1. Open the deployed portal and register using the email that should own the initial admin account.
2. Confirm the email if confirmation is enabled.
3. In Supabase **SQL Editor**, run this statement, replacing the email:

```sql
update public.profiles
set status = 'approved', role = 'admin'
where email = 'YOUR_EMAIL_ADDRESS';
```

4. Sign out and sign in again. The Administration section will appear.
5. To add more administrators, approve their accounts first, then run:

```sql
update public.profiles set role = 'admin' where email = 'ANOTHER_ADMIN_EMAIL';
```

## Local development

```bash
cp .env.example .env.local
# Add your Supabase URL and anon/publishable key to .env.local
npm install
npm run dev
```

## Important security notes

- Never expose the Supabase `service_role` key in client-side code.
- RLS is essential: do not disable it on these tables.
- The first admin must be promoted manually in the Supabase SQL Editor. Do not make public self-service admin registration available.
- This is the first functional portal foundation. Before a full production launch, configure email delivery, backups, privacy/retention policies, moderation rules and test all RLS policies with separate member/admin accounts.

## Current scope / next build phase

The first release includes member access, community posts, events, team sign-ups and member approvals. Gallery uploads, event creation UI, richer member profiles, password reset and push/email notifications can be added as the next phase.
