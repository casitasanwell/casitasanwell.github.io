# Casita Sanwell

A phone-first inventory catalog for a small resale shop: track pieces, prices and status, group outfits, and export landscape PDF decks and square listing photos.

## How it's put together

- **index.html** holds the whole app: screens, styles and logic in one file. No build step.
- **GitHub Pages** serves it from the `main` branch, repository root.
- **manifest.webmanifest** and **icons/** let it be added to an iPhone or Android home screen like an app.
- **Data:** stored in Supabase (items, outfits, settings tables plus a private `photos` bucket), synced between devices behind an email + password login. Each account sees only its own rows and photos (Row Level Security; see `supabase/setup.sql`).
- **Offline:** changes save on the device first and sync when there's a connection. A line under the title shows sync status.
- **Keys:** only the public (publishable) key lives in this code. The secret / service_role key must never be committed.
- **Keep-alive:** `.github/workflows/keep-alive.yml` pings the database every three days so the free project isn't paused.
- **Backups:** "Back up everything" saves a file with all items and photos to the device. "Restore" loads one back into the signed-in account.

## Libraries (loaded from cdnjs)

- jsPDF 2.5.1 — builds the PDF deck
- JSZip 3.10.1 — bundles square listing photos
- supabase-js 2.120.0 (jsDelivr) — sign-in, data and photo storage

## Before changing anything

1. Open the app and tap **Back up everything**.
2. Make the change, test it on a phone.
3. Push to `main`. GitHub Pages updates in a minute or two.

No personal data, names or real inventory belong in this repository.
