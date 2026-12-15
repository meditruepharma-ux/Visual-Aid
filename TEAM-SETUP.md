# Meditrue Visual Aid — GitHub-only owner edition

## How this version works
- GitHub stores the website files and keeps their version history.
- GitHub Pages can publish the product visual-aid library.
- `team.html` is now the Owner Desk: log doctor visits, search/filter history, edit/delete entries, export CSV, and download/restore a JSON backup.
- Visit records are stored in the browser's local storage on the device you use. They are **not** uploaded to GitHub, synchronized, or shared with another device.

## Use it
1. Open the Visual Aid website and choose **Owner Desk**.
2. Enter doctor interactions and follow-up dates.
3. Use **Download backup** regularly and keep the downloaded JSON file somewhere safe.
4. Use **Restore backup** if you change browser/device or need to recover records.
5. Use **Export CSV** to open visit history in Excel.

## Privacy and limitations
- There is no Supabase setup, database, password login, or cloud synchronization in this edition.
- Anyone with access to the same browser profile/device may be able to open the local records. Use a device/browser profile you control and protect it with your device lock.
- Clearing browser site data may erase visit records. Keep backups.
- Do not enter patient names, patient identifiers, diagnoses, prescriptions, or other sensitive patient information. Keep notes to professional doctor interactions.
- The product library is a public website when published through GitHub Pages. Do not store confidential information in it.

## When MRs join
GitHub Pages alone cannot securely provide individual accounts or shared private visit records. At that stage, add a secure backend (for example, a dedicated Supabase project) with individual logins and database access controls. It is not needed for your owner-only use today.
