# Kafalati · كفالتي

Keep purchase receipts and get a reminder before a warranty ends. Arabic first, works offline.

**Status:** phase 7 of 8. In the app you can register with a photo, photograph a receipt and review
what was read, or add products by hand, search and filter them, and get reminders before a warranty
ends. Everything works offline, and products and receipt images are synced between the user's
devices. My page changes the profile, the photo and the password, or deletes the account. Settings
has the language, theme, reminder times, app lock and export. The landing page tells the same story
in Arabic and English. Deployment and the release APK come next.

## Run the API

You need Docker.

1. Copy `apps/api/.env.example` to `apps/api/.env`.
2. Fill in the two secrets. The file shows the command that generates them.
3. Run `docker compose up --build`, then open <http://localhost:4000/health>.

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

You need Node.js 24 or later. The API is not needed.

```sh
npm ci
npm run web:dev
```

Open <http://localhost:3000> for Arabic, or <http://localhost:3000/en> for English. To show the
download and GitHub buttons, copy `apps/web/.env.example` to `apps/web/.env` and fill in the links.

`npm run web:check` runs lint, type-check, the build and the browser tests. Run
`npx playwright install chromium` once before it, or set `PW_CHANNEL=chrome` to use your own Chrome.
The build downloads the font from Google Fonts and serves it from the site itself.

## Documentation

- [Architecture and decisions](docs/architecture.md)
- [How sync works](docs/sync.md)
- [OpenAPI document](docs/openapi.json)
