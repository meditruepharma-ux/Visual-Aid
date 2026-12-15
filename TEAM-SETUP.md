# Meditrue Visual Aid — team rollout

This branch adds the first multi-user team workspace foundation while preserving the existing product presentation files.

## What is included
- `team.html`: individual email/password sign-in, role-aware workspace, doctor-visit logging, follow-up dates, and team-wide visit visibility for admins.
- `supabase/schema.sql`: profiles, roles, visit records, automatic MR profile creation, and row-level security (RLS).
- Existing `index.html` and product assets remain the product presentation library.

## Important: backend setup is required
The team portal is intentionally not connected to any database yet. Do not invite staff or enter real doctor data until the setup below is complete and tested.

1. Create a **new Supabase project dedicated to Visual Aid**. Do not reuse the Meditrue Billing ERP project/database.
2. In the new project's SQL Editor, run the complete `supabase/schema.sql` script.
3. In Authentication settings, keep email/password enabled and turn off public sign-ups. Invite users individually from Authentication → Users.
4. Create your own owner account first. Run the final admin-promotion SQL statement at the bottom of the schema, replacing `YOUR_ADMIN_EMAIL` with your account email.
5. Invite each MR from Authentication → Users. New profiles default to the `mr` role. Set their full name and territory in Table Editor → profiles.
6. Copy the new project's Project URL and anon/public key into the two constants at the top of `team.html`. The anon key is designed for browser use; **never use the service_role key**.
7. Deploy this branch to a private test URL or merge only after testing the checklist below.

## Access model
- MR: can read only their own profile and their own doctor-visit records; can create and update their own records.
- Admin: can read the whole team's profiles and visit records.
- Inactive accounts cannot access visit records.
- The product presentation library remains available at `index.html`. It contains no staff login gate yet; do not treat product content as confidential.

## Pre-launch test checklist
- [ ] Admin can sign in and sees all team visit records.
- [ ] MR A can create a visit and sees that visit.
- [ ] MR B cannot see MR A's visit (test by direct query as MR B).
- [ ] MR A cannot edit or delete MR B's visit.
- [ ] Admin can see both reps' records and filter the team list.
- [ ] Deactivating a profile blocks data access.
- [ ] Sign-out ends the session.
- [ ] Test on Android/iPhone and desktop.
- [ ] Back up the current main branch before production deployment.

## Current limitations
- This is a foundation, not a completed production rollout: backend URL/key, owner promotion, invitations, and security testing are still required.
- Admin invitation is performed in Supabase Dashboard for this first release; a secure server-side invitation workflow can be added later.
- The original `calls.html` remains a local-browser tracker and does not sync. Use `team.html` for the cloud team workflow after setup.
- Do not enter patient names, patient identifiers, diagnoses, prescriptions, or other sensitive patient data in visit notes. Keep notes to professional doctor interactions.
