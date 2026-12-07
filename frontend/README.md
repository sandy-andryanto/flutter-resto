# Sandy Resto - Flutter client

Mobile client for the Express + PostgreSQL backend in `../backend`.

## Setup

1. Start the backend (`../backend`: `npm install`, create the database, `npm run db:migrate`, `npm start`).
2. Point the app at it in `assets/.env`:
   - Android emulator: `APP_BACKEND_URL="http://10.0.2.2:8000"`
   - iOS simulator: `http://localhost:8000`
   - Physical device: `http://<LAN IP of the computer>:8000` (same Wi-Fi)
3. `flutter pub get && flutter run`

The project in this repo has no `android/` folder. Generate it once with
`flutter create --platforms=android .`, then in `android/app/src/main/AndroidManifest.xml`
make sure the `<manifest>` has `<uses-permission android:name="android.permission.INTERNET"/>`
and the `<application>` has `android:usesCleartextTraffic="true"` (needed for a plain `http://` backend in development).

Demo login (seeded by the backend): `admin@administrator.example.com` / `Qwerty123!`
