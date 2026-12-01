# Attendance API

Standalone NestJS/TypeORM API. It lives entirely under `backend/`; it does not change the Flutter or admin apps.
The development server listens on port `3001` by default, matching both clients.

## Setup

Node 22 recommended.

```powershell
cd backend
npm install
Copy-Item .env.example .env
# Set JWT_SECRET and DATABASE_URL, or leave DATABASE_URL empty for SQLite
npm run start:dev
```

Without `DATABASE_URL`, SQLite (via `better-sqlite3`) is stored at `SQLITE_PATH` (default `backend/data/attendance.sqlite`). In development, TypeORM uses `synchronize`; do not use this in production.

Set PostgreSQL with `DATABASE_URL=postgres://...`, `NODE_ENV=production`, and a strong `JWT_SECRET`. This project currently documents migrations as the production safe path: first run a development database and generate a migration with TypeORM CLI, place it in `src/migrations`, then set `DATABASE_URL` and run `npm run migration:run`. The script requires an explicit migration implementation and will not silently mutate a production schema.

Seed credentials are required and are never stored in source:

```powershell
$env:SEED_WORKER_CODE="..."
$env:SEED_WORKER_PIN="..."
$env:SEED_ADMIN_CODE="..."
$env:SEED_ADMIN_PIN="..."
npm run seed
```

The seed command exits with an explicit error when any variable is missing.

## Verification mode and limitations

All attendance events use `verificationMode: "mock"`. `livenessPassed` is treated as a client-reported mock boolean only; the API does not receive, store, or verify raw face images and does not claim biometric or liveness proof. Mock verification must be replaced by a real face/liveness service before production use. GPS `accuracyM > 50`, `isMocked`, and outside-radius events are rejected. Rejected events are retained by the server. Idempotency keys are unique and prevent duplicate accepted/rejected event rows.

All server decisions use Jakarta/WIB (`Asia/Jakarta`). Check-in is allowed 07:00–12:00; checkout is allowed from 16:00; late begins after 08:00 and overtime begins after 17:00.

## Commands

- `npm run start:dev`
- `npm run build`
- `npm test`
- `npm run seed`
- `npm run migration:run`

## Route shapes

The API is under `/api`. `POST /api/auth/login` returns `{accessToken,user:{id,employeeCode,name,role,jobTitle,location}}`.
`GET /api/attendance/today` returns `{workDate,serverTime,attendance,location,distanceM,accuracyM,canCheckIn,canCheckOut}`.
Attendance event submission returns `{attendance,event,serverTime,status,lateMinutes,overtimeMinutes,distanceM,verificationMode:"mock"}`.
