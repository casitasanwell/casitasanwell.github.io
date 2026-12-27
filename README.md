# Casita Sanwell

A phone-first inventory catalog for a small resale shop: track pieces, prices and status, group outfits, and export landscape PDF decks and square listing photos.

## How it's put together

- **index.html** holds the whole app: screens, styles and logic in one file. No build step.
- **GitHub Pages** serves it from the `main` branch, repository root.
- **manifest.webmanifest** and **icons/** let it be added to an iPhone or Android home screen like an app.
- **Data (current version):** saved in the browser on the device you use (IndexedDB). Use "Back up everything" regularly.
- **Data (next version):** moving to Supabase, so items sync between phone and laptop behind a login. Only the public (anon/publishable) key will ever live in this code. The secret / service_role key must never be committed.

## Libraries (loaded from cdnjs)

- jsPDF 2.5.1 — builds the PDF deck
- JSZip 3.10.1 — bundles square listing photos

## Before changing anything

1. Open the app and tap **Back up everything**.
2. Make the change, test it on a phone.
3. Push to `main`. GitHub Pages updates in a minute or two.

No personal data, names or real inventory belong in this repository.
