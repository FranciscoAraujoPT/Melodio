# Melodio

Flutter app for musicians and the people who hire them.

## Getting Started

FlutterFlow projects are built to run on the Flutter _stable_ release.

## Backend

The app no longer uses Firebase. It talks to the Melodio API server in
[`server/`](server/README.md) (Node.js + PostgreSQL), which handles accounts,
data, file uploads, realtime updates and Stripe.

Run it locally (two terminals):

```powershell
cd server
npm install
copy .env.example .env   # set JWT_SECRET (and the Stripe keys for payments)
npm run db
```

```powershell
cd server
npm run dev
```

Then run the app. It finds the API at `http://localhost:8080`
(`http://10.0.2.2:8080` on the Android emulator). On a real phone, pass your
computer's LAN address:

```powershell
flutter run --dart-define=API_URL=http://192.168.1.10:8080
```

For Flutter web, add its origin (e.g. `http://localhost:3000`) to `CORS_ORIGINS`
in `server/.env`.

### Build settings

Pass these with `--dart-define=NAME=value` (all optional):

| Name | Meaning |
| --- | --- |
| `API_URL` | address of the API server |
| `STRIPE_LIVE` | `true` for real payments (the server needs `STRIPE_MODE=live`) |
| `SUPPORT_EMAIL` | where "Contactar" and "Reportar utilizador" send email |
| `APP_URL` | public web address, used in shared profile links |
| `GOOGLE_MAPS_KEY_IOS`, `GOOGLE_MAPS_KEY_ANDROID`, `GOOGLE_MAPS_KEY_WEB` | Google Maps/Places keys |

The terms and privacy texts in `lib/legal_texts.dart` are a draft and should be
reviewed by a lawyer before publishing the app.
