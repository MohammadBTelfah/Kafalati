# Kafalati · كفالتي

Keep purchase receipts and get a reminder before a warranty ends. Arabic first, works offline.

| Live | Link |
|---|---|
| Website | [Arabic](https://kafalati.vercel.app), [English](https://kafalati.vercel.app/en) |
| Android app | [Download the APK](https://github.com/MohammadBTelfah/Kafalati/releases/latest/download/kafalati.apk) |
| API | [Status](https://kafalati-api.onrender.com/health). The first request can take about a minute. |

Photograph a receipt once. Kafalati reads the store, date and price, and you review them before saving.
It then counts down each warranty and reminds you 30 days and 7 days before the end. Everything works
without a connection, and syncs when there is one.

[![Landing page in Arabic, with a paper receipt next to the headline](docs/screenshots/landing.png)](https://kafalati.vercel.app)

| Home | Products | Details |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="240" alt="Home page with the warranty that ends first, the value of covered devices and a timeline"> | <img src="docs/screenshots/list.png" width="240" alt="Product list with search, filters and the time left for each warranty"> | <img src="docs/screenshots/details.png" width="240" alt="Product page shaped like a receipt, with 12 days left"> |
| **Dark** | **English** | **Welcome** |
| <img src="docs/screenshots/dark.png" width="240" alt="Home page in the dark theme"> | <img src="docs/screenshots/english.png" width="240" alt="Product page in English in the dark theme"> | <img src="docs/screenshots/welcome.png" width="240" alt="Welcome page that explains the app in three steps"> |

The products in the screenshots are examples.

## What is inside

| Folder | Part | Made with |
|---|---|---|
| `apps/mobile` | Android and iOS app | Flutter, Riverpod, Drift |
| `apps/api` | API | Express, TypeScript, MongoDB, Zod |
| `apps/web` | Landing page | Next.js, GSAP, Lenis |

```mermaid
flowchart LR
  APP[Mobile app with its own database] <-->|Sync| API[API]
  API --> MONGO[(MongoDB)]
  API --> IMAGES[(Cloudinary: private images and OCR)]
  APP -->|Signed upload| IMAGES
  WEB[Landing page] -->|APK link| RELEASES[GitHub Releases]
```

Three decisions shaped the project:

- **The phone's database comes first.** Each change is saved on the phone and queued in one
  transaction, then sent. Repeating a request changes nothing, and a conflict never loses an edit
  silently. [How sync works](docs/sync.md) has the details.
- **The user confirms what was read.** Reading a receipt only fills in the form. The original text
  stays visible, and unclear dates are asked about.
- **Images go straight to private storage.** The API only signs the upload link, so
  large photos never pass through it.

The other decisions and their reasons are in [docs/architecture.md](docs/architecture.md).

## Run the API

You need Docker.

1. Copy `apps/api/.env.example` to `apps/api/.env`.
2. Fill in the two secrets. The file shows the command that generates them.
3. Run `docker compose up --build`. The API listens on port 4000, and `/health` shows its status.

The public API is at <https://kafalati-api.onrender.com/health>.

### Reading receipts

This part is optional. Without it, everything else works, and products are added by hand.

1. Create a [Cloudinary](https://cloudinary.com) account and copy the three `CLOUDINARY_` values from
   its API Keys page to `apps/api/.env`.
2. With `OCR_PROVIDER=mock`, images are really uploaded, but the text is always the same example. The
   app says so on the review page.
3. To read real receipts, turn on the add-on "OCR Text Detection and Extraction" in the Cloudinary
   console, then set `OCR_PROVIDER=cloudinary`.

## Develop and test

You need Node.js 24 or later.

```sh
npm ci
npm run api:check
```

This runs lint, type-check, the OpenAPI check and all tests. The tests start their own temporary
MongoDB, which is downloaded on the first run (up to 900 MB on Windows). To use an installed copy
instead, set `MONGOMS_SYSTEM_BINARY` to the path of `mongod`.

After changing a Zod schema, run `npm run openapi -w @kafalati/api`.

## Run the app

Start the API, then follow the [mobile README](apps/mobile/README.md).

## Run the landing page

The page is live at <https://kafalati.vercel.app>, and in English at <https://kafalati.vercel.app/en>.

To work on it, you need Node.js 24 or later. The API is not needed.

```sh
npm ci
npm run web:dev
```

The command prints the address of your own copy. To show the
download and GitHub buttons, copy `apps/web/.env.example` to `apps/web/.env` and fill in the links.

`npm run web:check` runs lint, type-check, the build and the browser tests. Run
`npx playwright install chromium` once before it, or set `PW_CHANNEL=chrome` to use your own Chrome.
The build downloads the font from Google Fonts and serves it from the site itself.

## Documentation

- [Architecture and decisions](docs/architecture.md)
- [Deployment](docs/deployment.md)
- [How sync works](docs/sync.md)
- [OpenAPI document](docs/openapi.json)
