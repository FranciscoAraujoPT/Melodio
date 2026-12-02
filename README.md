# Melodio

A new Flutter project.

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
