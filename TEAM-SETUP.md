# Meditrue Visual Aid — owner-first setup

We will activate this for the owner account first. No MR accounts are needed for the initial test. The team-ready structure remains in place for future hiring.

## What is included
- `team.html`: email/password login, owner dashboard, doctor-visit logging, follow-up dates, and role-based access.
- `supabase/schema.sql`: user profiles, visit records, and database row-level security (RLS).
- `index.html` and product pages: the existing visual-aid library.

## One-time setup — owner account only

1. Create a **new Supabase project dedicated to Visual Aid**. Do not reuse the Meditrue Billing ERP Supabase project.
2. In the new project's SQL Editor, run the complete `supabase/schema.sql` file from this repository.
3. In Supabase Authentication settings, keep email/password enabled and turn **off public sign-ups**.
4. In Authentication → Users, create/invite only your own owner login email.
5. In SQL Editor, run the admin-promotion statement at the bottom of `supabase/schema.sql`, replacing `YOUR_ADMIN_EMAIL` with the exact email you used in step 4.
6. Copy the Supabase **Project URL** and **anon/public key** into the two configuration constants at the top of `team.html`.
   - The anon/public key is intended for browser use.
   - Never paste a `service_role` or secret key into `team.html`, GitHub, or a browser.
7. Open the Team Login page and sign in with your owner email. Add one test doctor visit and confirm it appears in your visit list.

## Later, when MRs join
Invite each MR individually from Supabase Authentication → Users. New accounts automatically receive the `mr` role. Add their name and territory in the `profiles` table. MRs can access only their own visit records; the owner/admin can see the team records.

## Important safeguards
- Do not enter patient names, patient identifiers, diagnoses, prescriptions, or other sensitive patient data in visit notes. Record only professional doctor interactions.
- The old `calls.html` tracker saves data in that browser only; it does not sync. Use `team.html` after the cloud setup is complete.
- Product visual-aid pages remain public in this version; do not store confidential material there.
- The portal is not live until the dedicated Supabase project is configured and this branch is deployed.
