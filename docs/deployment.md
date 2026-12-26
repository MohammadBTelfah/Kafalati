# Deployment

| Part | Where | Why |
|---|---|---|
| API | [Render](https://render.com), from `render.yaml` | It runs all the time, which the timers and the rate limits in memory need. |
| Database | [MongoDB Atlas](https://www.mongodb.com/atlas) | Its free cluster is a replica set, so transactions work. |
| Images and OCR | [Cloudinary](https://cloudinary.com) | Already used in development. |
| Landing page | [Vercel](https://vercel.com) | Made for Next.js. |
| APK | GitHub Releases | A fixed address for the newest version. |

All of them have a free plan. Deploy in this order, because each step needs the address of the one
before it.

## 1. API

1. Sign in to Render with GitHub, then choose **New > Blueprint** and this repository.
2. Render reads `render.yaml` and asks for `MONGODB_URI` and the three `CLOUDINARY_` values. It
   creates the two token secrets itself.
3. In Render, open the service, then **Connect > Outbound**, and copy the address ranges. In Atlas,
   add each one under **Network Access**. Until then, the deploy fails because the database refuses
   the connection.
4. Open `https://<service>.onrender.com/health`. It answers `{"status":"ok"}`.

A free service sleeps after 15 minutes without requests. The next request takes about a minute. The
app waits for it, and everything that works offline is not affected.

`TRUST_PROXY_HOPS` is the number of proxies in front of the API. The policy header of any answer has
the start of a hash of the address that the API sees. Compare it with the hash of your own address:

```sh
curl -sI https://<service>.onrender.com/v1/me | grep -i ratelimit-policy
```

## 2. APK

The app is signed with a key that exists only outside the repository. **Keep a copy of the key and
its passwords.** Android installs an update only if it has the same key.

1. For a new key, run
   `keytool -genkeypair -keystore kafalati-release.jks -alias kafalati -keyalg RSA -keysize 4096 -validity 10000`.
2. Create `apps/mobile/android/key.properties` with `storeFile`, `storePassword`, `keyAlias` and
   `keyPassword`. Git ignores this file.
3. Raise `version` in `apps/mobile/pubspec.yaml`. The number after `+` must grow with each release.
4. Release builds need Java 21 or later. With an older one, Android's lint stops with
   `NoSuchMethodError`. `flutter doctor -v` shows the version in use, and
   `flutter config --jdk-dir <folder>` changes it. The Java inside Android Studio works.
5. Build it with the address of the API:

   ```sh
   flutter build apk --release --target-platform android-arm,android-arm64 --dart-define=API_BASE_URL=https://<service>.onrender.com
   ```

6. On GitHub, choose **Releases > Draft a new release**, create a tag such as `v1.0.0`, and attach the
   file under the name `kafalati.apk`.

The newest version is then always at
`https://github.com/<owner>/<repository>/releases/latest/download/kafalati.apk`. The repository must
be public for others to open it.

## 3. Landing page

1. In Vercel, import this repository and set **Root Directory** to `apps/web`.
2. Add `APK_URL` and `GITHUB_URL` as environment variables. `SITE_URL` is only needed for an address of
   your own.
3. After changing a variable, deploy again.
