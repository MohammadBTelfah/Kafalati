# Architecture

```mermaid
flowchart LR
  subgraph Phone
    UI[Flutter UI] --> DB[(Drift / SQLite)]
    DB <--> SYNC[Sync engine]
  end
  SYNC <-->|HTTPS, JSON| API[Express API]
  API --> MONGO[(MongoDB replica set)]
  UI -->|Signed upload| IMAGES[(Cloudinary, private images and OCR)]
  API --> IMAGES
  WEB[Next.js landing page]
```

How each part goes online is described in [deployment.md](deployment.md).

## API layout

Each folder in `apps/api/src/modules` has routes, a controller, a service and a schema. Controllers
only parse input and send output; services hold the logic. `docs/openapi.json` is generated from the
Zod schemas, and CI fails when it is out of date.

## Authentication

- Passwords use argon2id with OWASP's settings (19 MiB, 2 passes, 1 lane).
- Access tokens are JWTs that last 15 minutes. Refresh tokens last 30 days from their last use.
- One `sessions` document is one signed-in device, and is the refresh token family. It holds only
  the SHA-256 hash of the current refresh token. A refresh swaps the hash in one atomic update.
- Refresh tokens are signed. A token with a valid signature but a different hash must therefore be
  an old one, so the session is deleted. A forged token fails the signature check and changes nothing.
- Every authenticated request also checks that the session still exists. This costs one lookup by
  primary key, and makes logout and revocation immediate.

## Profile

- Registration takes a name, a phone number, an email and a password. The photo is optional and is
  uploaded after the account exists, so a failed upload never blocks registration.
- Phone numbers are stored in the international form (E.164). The app adds the country's dial code.
- The photo is sent as a file, up to 2 MB. The server checks its first bytes, then draws it again as a
  512 px JPEG. This removes the location and anything else hidden in the file.
- Only its owner can read a photo. `photoVersion` changes with every upload, so the app knows when to
  load it again.
- `PATCH /v1/me` changes the name and the phone number. The email is the login name and stays, because
  changing it safely needs email verification.
- `POST /v1/auth/password` asks for the current password and signs out every other device.

## Products

- Purchase and warranty dates are `YYYY-MM-DD` strings from end to end. The server works out
  `warrantyEndDate`, and clamps to the last valid day of the month.
- Every write first takes the user's next `syncSeq`, in the same transaction. Writes by one user
  therefore run one after another, and a sync cursor can never miss a number that commits late.
- Deleting a product sets `deletedAt`. Deleting an account removes its records completely.
- The status filter needs the user's local date, so the client sends it as `today`.
- The app reads and writes products only through `/v1/sync`, which is described in
  [sync.md](sync.md). It accepts `receiptImageKey` only for an image that the same user uploaded.

## Receipts

1. The app asks for an upload link. The server picks the image's key, `receipts/<user>/<random>`, and
   signs it together with the allowed types (JPEG, PNG, WebP). The link works for 10 minutes.
2. The app sends the image straight to Cloudinary, without the user's token. Cloudinary shrinks it to
   2400 px, removes its location and other hidden data, and keeps it private.
3. The app asks for a scan. The server checks that the key belongs to the user, reads the text, and
   deletes the image, whether reading worked or not.
4. The app opens the form with the result. Nothing is saved until the user presses save.

- `OcrProvider` returns lines of text and `parseReceipt` finds the fields in them, so another provider
  only has to return lines. Both Arabic and Latin digits work.
- Every field has a confidence. A field that is not found is null, never a guess at a default. The app
  asks the user to check everything below 0.85.
- Receipt text is never logged. Deleting an account deletes its images first. If that fails, the
  account stays, so the user can try again.

## Mobile app

Each feature has `data`, `domain` and `presentation` folders. Shared code is in `core`.

- `AuthRepository` owns the session and keeps it in secure storage as one value.
- Requests that get a 401 at the same time share one refresh, because a refresh token works once.
- Only a clear refusal by the server ends the session. Without a connection the user stays signed in.

- The router shows the logo until the saved session is read and two seconds have passed. Then it
  opens the home screen, or the welcome page for someone who is signed out.

### Navigation

- Three main pages keep their state behind the bar at the bottom: products, my page and settings. The
  menu at the side opens the same pages and the common actions. Every other page covers the bar.
- Back closes the menu, then returns to the products, then leaves the app.
- The router opens the product of a tapped reminder, so this works from every page.
- `LeaveAccount` is the only way out of an account. It stops sync, deletes the account on the server
  if asked, then clears products, images, reminders and the app lock from the phone.

### Settings and app lock

- Settings belong to the phone, not to the account. They are one value in secure storage.
- The lock asks for the phone's own fingerprint, face or code when the app opens, and after a minute
  away. Taking a photo or choosing a file is normally shorter than that. The app never sees the
  fingerprint.
- `LockGate` sits above all pages and dialogs, and also covers them in the phone's list of open apps.
- The lock is a screen in front of the data. The local database itself is not encrypted; Android and
  iOS protect it with the app's private folder.
- The export is a CSV file. Text that a spreadsheet would run as a formula gets an apostrophe in front.

### Look

- The one bright thing on a page is the receipt. `ReceiptPaper` always uses the light colors, so it
  stays white paper in the dark theme. It takes a builder, because what is printed on it must read
  its colors from inside the paper. Forms and settings sit on the quieter `Panel`.
- The dark theme is neutral gray, without the plum of the logo. Coral marks only the main action, and
  the add button is the same on all three main pages, at the end of the bottom bar.
- The home screen opens with the receipts of the warranties that end first, up to eight, side by side.
  They pass by on their own every three seconds, back and forth, and wait while a finger is on
  them. They stay still with "remove animations" or a screen reader. A single receipt is left out of the list below.
- Below them are the value of everything still under warranty, added up per currency, and a line from
  today to the last end. Each product stands at its place on the line. Positions are rounded, so
  that every pin is wide enough to tap, and products that end close together share one.
- The bar, the time left, the stamp and the pins turn from green to orange for the last 30 days, and to
  red for the last week. This is only a color: the status in words, the filters and the reminders still
  use the same three statuses. The rest of the bar has a light tint of the same color, so it stays
  visible when almost nothing is left.
- Swiping a product in the list in either direction, or a long press, uncovers edit and delete. On the
  receipts side by side only the long press does, because swiping turns to the next one.
  `SwipeActions` never acts on the swipe itself, so nothing is deleted by accident, and screen
  readers get both as named actions. `deleteProduct` offers undo here and on the details page.
- `ActionBar` keeps save, edit and delete in reach below a long page.
- The native launch screens have a dark color of their own, the same as `header` in `AppColors.dark`.

### Motion

- Controls take 150 to 350 ms, the stamp and the ring at most 600 ms. Nothing waits for a motion.
- With "remove animations" on the phone, everything appears in its final state.
- A deleted receipt tears as a picture above the next page, while the deletion happens at once.

### Products on the phone

- Screens read products only from the local Drift database, never from the network.
- `ProductRepository` belongs to one user, and every query is limited to that user.
- Dates are `CalendarDate` values, stored as `YYYY-MM-DD`, with the same month rule as the API.
- Prices are integers in the smallest unit of the currency. They are never parsed as doubles.
- Deleting only sets `deletedAt`, so undo is possible and sync can send the deletion.
- Logging out deletes the user's products and reminders from the phone. When the server ends the
  session, both stay on the phone.

### Receipt images on the phone

- Images are files in the app's private folder. The database keeps only the file name.
- Images that no product uses are deleted when the app opens and after logging out. Not at once,
  because deleting a product can be undone. New files are spared, because sync may still need them.
- The camera and the gallery leave copies in the temporary folder. The app deletes them after every use.
- Version 2 of the local database added the file name, and version 3 added sync. Products from older
  versions are kept, and sent to the account.

### Reminders

- `planReminders` turns the products into a list of notifications at 10:00 on the phone's clock. The
  user picks the days before the end: 60, 30, 14, 7 or 1. The default is 30 and 7.
- `ReminderController` compares that list with the last one after every change to the products, the
  chosen days or the language, and whenever the app returns to the screen. If it differs, it replaces everything that is
  scheduled. This also covers a new time zone, but only once the app is opened.
- The app asks for permission after the first product with a reminder is saved.

## Landing page

- The page follows one receipt: crumpled, faded, scanned, saved, reminded about, and synced. The dark
  parts are the app's dark theme, and the light middle part is a wide paper with torn edges.
- Every section is HTML from the server. One client component, `motion.tsx`, loads GSAP and Lenis
  after the page is usable. Without JavaScript, or with reduced motion, the steps stand side by side.
- A small inline script sets `data-motion` before the first paint, so the pinned layout is there from
  the start and nothing jumps. If the animations cannot load, it is removed again.
- Pinned scenes use `position: sticky` in a tall section, and ScrollTrigger only moves their content.
- GSAP's ticker drives Lenis, and ScrollTrigger updates when Lenis scrolls: one loop for everything.
- The receipt in the hero is drawn with WebGL from the HTML receipt behind it, about 250 lines without
  a 3D library. It draws only while it unfolds. Without WebGL, the HTML receipt is shown.
- The headline is split into two lines in the copy itself. Arabic text is never split into letters.
- `proxy.ts` sends a content security policy with a new nonce for each request, so pages are rendered
  on demand.
- The links come from `APK_URL` and `GITHUB_URL`. Only https addresses are accepted, and a missing
  one hides its button.

## Brand

The logo is a receipt with a check. The source is the
[Figma file](https://www.figma.com/design/vjoGO36gx6HXaLCmAzmF8j), and `docs/brand` has exports. The
app draws the same shape in `BrandMark`, and Android uses it as a vector for the icon and launch screen.

## Decisions

| Decision | Reason |
|---|---|
| npm workspaces | Built into Node; no extra tool to install. |
| TypeScript 6.0, not 7 | typescript-eslint does not support 7 yet. |
| No CSRF tokens | The API uses no cookies. Browsers never attach the bearer token on their own, so there is nothing to forge. |
| Rate limits kept in memory | Redis is out of scope. With several API instances, each one counts separately. |
| No grace period for reused refresh tokens | The rule is strict. If a response is lost on a bad connection, retrying the old token signs the user out. The app must keep unsynced data when this happens. |
| Registration reveals that an email is taken | Avoiding this needs email verification, which is out of scope. Login does not reveal it. |
| Client errors are not logged | Parser errors include the raw body, which can hold a password. |
| MongoDB has no password in Compose | It is for local development, and its port is not published. Production must use an authenticated URI. |
| API returns `id`, not `_id` | `_id` is a MongoDB detail. It stays inside the database. |
| Fixed list of product categories | The app can translate them and show an icon for each. |
| `PATCH` has no version check | The app saves through sync, which handles conflicts. |
| Conflicts compare values, not versions of each field | The server needs no history. The phone already knows what the user saw. |
| A deletion wins over a late edit | A deleted product never returns by surprise. The user is told and can restore it. |
| No sync while the app is closed | Phones run background work at unreliable times. Nothing is lost, it only arrives later. |
| `material_ui` package | Flutter 3.50 moved Material out of the SDK into this package. |
| Arabic whatever the phone language is | It is the product's default. The welcome page has a language switch. |
| Generated Dart files are committed | The app builds right after cloning. CI fails when they are out of date. |
| Android backup is off | Restored secure storage cannot be decrypted on another phone. |
| Logging out offline leaves the server session open | The phone forgets its tokens at once. The session expires after 30 days without use. |
| Welcome page instead of three onboarding steps | It explains the same three things on one page, with nothing to skip. |
| Phone numbers are neither verified nor unique | Verifying needs a paid SMS service. Without it, a unique number would let anyone block its real owner. |
| Profile photos are kept in MongoDB | They are small, and are deleted in the same transaction as the account. |
| Cloudinary instead of Google Cloud Storage and Vision | One account and three settings cover both storage and OCR. Its OCR add-on uses Google Vision. |
| Cloudinary settings are optional | The project runs without an outside account. Only reading receipts is then unavailable. |
| The scanned image is deleted after reading | Most scans are never saved. A saved product uploads its image once more. |
| Unused images are deleted by a timer in the API | A separate job would need more infrastructure. Several instances can run it at the same time. |
| File size is limited by Cloudinary | A signed upload cannot carry a smaller limit. The app shrinks photos to 2400 px before sending. |
| At most 60 scheduled reminders | iOS keeps 64 and drops the rest. The nearest ones are kept, and later ones follow when the app is opened. |
| Reminders may arrive up to an hour late | Android needs a special permission for exact alarms, and a warranty reminder does not need one. |
| Only 0-9 digits in Arabic | Prices, dates and serial numbers look the same as on the receipt. Arabic digits can still be typed. |
| A wrong current password gives 403, not 401 | The app answers a 401 by refreshing its token, which would not help here. |
| The lock accepts the phone's code | A wet finger or a broken sensor must not lock the owner out. |
| Losing the phone's screen lock turns the app lock off | There is nothing left to ask for, and removing it already needed the code. |
| Deleting an account needs a connection | The server must confirm it. Until then nothing on the phone changes. |
| Search and sorting run in memory | A person has at most a few hundred products, and Arabic spelling is easier to normalize in Dart than in SQL. |
| Landing page is rendered for each request | A strict content security policy needs a new nonce each time. The page is small, so this is quick. |
| `eslint-config-next` is not used | It brings an outdated ESLint. Next's own rules are added directly instead. |
| Sample receipts on the landing page | They show what the app does. The store and prices are invented, and no real brand appears. |
| Render for the API, not serverless functions | Rate limits and the image cleanup live in the memory of one running process. |
| The app waits up to 90 seconds for an answer | A free server sleeps, and needs about a minute to wake up. Without a connection, the app still knows within 10 seconds. |
| Without the signing key, a release APK is unsigned | A debug key would make an APK that can never be updated. |
| APK on GitHub Releases, not Google Play | It needs no paid developer account. |
