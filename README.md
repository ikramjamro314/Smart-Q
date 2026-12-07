# SmartQ

SmartQ is a clinic queue and appointment management system built to reduce waiting room congestion. Patients can browse clinics and doctors, book appointments or join a queue, pay online, and track their live token position from their phone. Clinic staff and admins can manage doctors, queues, and patient tokens from the web dashboard.

## Project Structure

This repository holds the entire SmartQ project in one place so you can clone and run everything locally:

- `lib/`, `android/`, `ios/`, `pubspec.yaml`: SmartQ Flutter mobile app for patients
- `web-backend/`: SmartQ Next.js web dashboard and Express + Socket.io backend server
  - `web-backend/app/`: Next.js frontend pages and API routes
  - `web-backend/backend/server/`: Express REST API and Socket.io real time server
- `supabase/`: Database schema and Supabase configuration

## How Web, Backend, and App Connect

All three parts share the same **Supabase** project for authentication and PostgreSQL data storage.

1. **Next.js Web App (Port `3000`)**
   - Serves the clinic admin dashboard and web pages.
   - Provides Next.js API routes under `web-backend/app/api/`.
   - In local development, `web-backend/next.config.ts` automatically forwards queue, token, doctor slot, payment, and `/socket.io` requests to the Express backend on port `8001`.

2. **Express + Socket.io Backend (Port `8001`)**
   - Runs independently in `web-backend/backend/server/server.js`.
   - Handles live queue operations, token creation and calling, doctor slots, and Safepay payments/webhooks.
   - Pushes real time queue and payment updates over WebSockets using Socket.io (and Redis via `REDIS_URL` when configured).

3. **Flutter Mobile App**
   - Connects directly to Supabase for user login and session management.
   - Sends HTTP API requests using `API_URL` from the root `.env` file (pointing to the Next.js server, which also proxies backend routes).
   - Connects directly to the Express Socket.io server using `SOCKET_URL` from the root `.env` file for live token tracking and payment status updates.

## Running SmartQ Locally

### Prerequisites

- Flutter SDK
- Node.js (v18 or newer) and npm
- A Supabase project (plus Redis and Safepay keys if testing real time scaling and payments)

### 1. Set up Web and Backend Environment

Create `web-backend/.env.local`. Both Next.js and the Express server read from this file.

Typical variables used in `web-backend/.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=your_supabase_publishable_key
SUPABASE_SECRET_KEY=your_supabase_service_role_key
NEXT_PUBLIC_API_URL=http://localhost:8001
PORT=8001
ALLOWED_ORIGINS=http://localhost:3000

# Optional / feature specific
REDIS_URL=
RESEND_API_KEY=
RESEND_FROM_EMAIL=
SAFEPAY_ENV=sandbox
SAFEPAY_API_HOST=
SAFEPAY_MERCHANT_API_KEY=
SAFEPAY_SECRET_KEY=
SAFEPAY_WEBHOOK_SECRET=
INTERNAL_SERVICE_SECRET=
```

### 2. Install and Run the Backend

Open a terminal in `web-backend`:

```bash
cd web-backend
npm install
npm --prefix backend/server install
npm run dev:backend
```

The Express and Socket.io server will start on `http://localhost:8001`.

### 3. Run the Web App

Open a second terminal in `web-backend`:

```bash
cd web-backend
npm run dev
```

The Next.js web dashboard will start on `http://localhost:3000`.

### 4. Set up and Run the Flutter App

In the repository root, create or update `.env` with your local URLs and keys:

```env
SUPABASE_URL=your_supabase_url
SUPABASE_PUBLISHABLE_KEY=your_supabase_publishable_key
GOOGLE_IOS_CLIENT_ID=your_google_ios_client_id
GOOGLE_WEB_CLIENT_ID=your_google_web_client_id

# Use 10.0.2.2 for Android Emulator, localhost for iOS Simulator/Desktop, or your LAN IP for a physical device
API_URL=http://10.0.2.2:3000
SOCKET_URL=http://10.0.2.2:8001
WEB_URL=http://10.0.2.2:3000
```

Then install packages and run the app from the root directory:

```bash
flutter pub get
flutter run
```

If `API_URL` or `SOCKET_URL` are left empty, the app falls back to the deployed production URLs.
