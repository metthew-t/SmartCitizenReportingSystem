# Supabase Database & Backend Hosting Setup

## Important Architecture Note
Supabase is a **managed PostgreSQL + PostGIS database** (plus Storage and Auth), not a Python/Django web server host.
To run the full Adama Smart Citizen backend with Supabase:
- **Database**: Hosted on **Supabase PostgreSQL**
- **Django REST API (`backend/`)**: Hosted via Docker on **Render** (`render.yaml`), Railway, Fly.io, or any VPS, connected to Supabase using `DATABASE_URL`.

---

## Step 1: Create & Prepare Your Supabase Database

1. Sign in to [Supabase](https://supabase.com) and create a new project (e.g. `adama-smart-citizen`).
2. Open **SQL Editor** in the Supabase dashboard and run:
   ```sql
   CREATE EXTENSION IF NOT EXISTS postgis;
   ```
3. Go to **Project Settings -> Database -> Connect** (top bar **Connect** button):
   - Select **URI** and **Transaction Pooler** (port `6543`, IPv4-compatible — recommended for Render/Docker hosts) or **Session Pooler** (port `5432`).
   - Copy the connection string, e.g.:
     ```text
     postgresql://postgres.<PROJECT_REF>:<YOUR_DB_PASSWORD>@aws-0-<REGION>.pooler.supabase.com:6543/postgres
     ```

---

## Step 2: Connect the Django Backend (`backend/`)

`backend/config/settings.py` is pre-configured for Supabase:
- Automatically enables **SSL (`sslmode=require`)** when `supabase.` is in `DATABASE_URL` or `DB_SSL_REQUIRE=True`.
- Automatically sets **`DISABLE_SERVER_SIDE_CURSORS = True`** and **`CONN_MAX_AGE = 0`** when using the Supabase Transaction Pooler (port `6543`) to prevent PgBouncer prepared-statement/cursor errors.
- On container boot (`backend/Dockerfile`), Django automatically runs:
  1. `python manage.py migrate --run-syncdb`
  2. `python manage.py seed_departments` (seeds all 33 Adama City departments idempotently)
  3. `python manage.py collectstatic --no-input`

### Environment Variables to Set on Your Backend Host (Render / Railway / `.env`)
```env
DATABASE_URL=postgresql://postgres.<PROJECT_REF>:<YOUR_DB_PASSWORD>@aws-0-<REGION>.pooler.supabase.com:6543/postgres
DB_SSL_REQUIRE=True
SECRET_KEY=<generate-a-long-random-secret>
DEBUG=False
ALLOWED_HOSTS=*
TELEGRAM_BOT_TOKEN=<from-@BotFather>
TEXTBEE_API_KEY=<optional>
TEXTBEE_DEVICE_ID=<optional>
FIREBASE_SERVER_KEY=<optional>
```

---

## Step 3: Verify Connection

After deploying or starting locally with `.env`:
1. Check health endpoint:
   ```text
   GET https://<your-backend-host>/api/v1/ping/
   ```
   Expected: `{"status": "ok"}`
2. Check departments seeded from Supabase:
   ```text
   GET https://<your-backend-host>/api/v1/departments/
   ```
3. In **Supabase -> Table Editor**, verify `accounts_user`, `core_department` (33 rows), and `core_report` tables appear.
