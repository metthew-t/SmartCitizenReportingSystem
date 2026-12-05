# Supabase Database & Backend Hosting Setup

## Important Fact About Supabase
Supabase provides:
- **Managed PostgreSQL + PostGIS Database**
- **File Storage (S3-compatible)**
- **Edge Functions (Deno / TypeScript only)**

Supabase **cannot** host a Python / Django server (`backend/`) directly.
To stop using Render completely and host with Supabase:
- **Database**: Hosted on **Supabase PostgreSQL**
- **Django Backend (`backend/Dockerfile`)**: Hosted on any Docker/Python host (**Railway**, **Koyeb**, **Fly.io**, or your own **VPS / Docker**) pointing to Supabase via `DATABASE_URL`.

---

## Step 1: Create Your Supabase Database & Password

1. Sign in to [Supabase](https://supabase.com) and create a new project.
2. Save the **Database Password** you enter during project creation.
   - If you forgot it, go to **Project Settings -> Database -> Reset database password**.
3. Open **SQL Editor** in Supabase and run:
   ```sql
   CREATE EXTENSION IF NOT EXISTS postgis;
   ```
4. Click **Connect** at the top of the Supabase dashboard -> choose **URI** -> **Transaction Pooler (port 6543)**:
   ```text
   postgresql://postgres.<PROJECT_REF>:<YOUR_SUPABASE_PASSWORD>@aws-0-<REGION>.pooler.supabase.com:6543/postgres
   ```

---

## Step 2: Configure Environment Variables

Set these environment variables on your backend host (Railway / Koyeb / Fly.io / VPS `.env`):

```env
DATABASE_URL=postgresql://postgres.<PROJECT_REF>:<YOUR_SUPABASE_PASSWORD>@aws-0-<REGION>.pooler.supabase.com:6543/postgres
DB_SSL_REQUIRE=True
SECRET_KEY=<long-random-secret-key>
DEBUG=False
ALLOWED_HOSTS=*
CORS_ALLOWED_ORIGINS=https://smart-citizen-reporting-system.vercel.app
TELEGRAM_BOT_TOKEN=<from-@BotFather>
TEXTBEE_API_KEY=<optional>
TEXTBEE_DEVICE_ID=<optional>
FIREBASE_SERVER_KEY=<optional>
```

`backend/config/settings.py` automatically detects Supabase and enables:
- `sslmode=require`
- `DISABLE_SERVER_SIDE_CURSORS = True`
- `CONN_MAX_AGE = 0` for Transaction Pooler port `6543`

---

## Step 3: Deploy the Backend Container (`backend/Dockerfile`)

Example with Docker on any VPS or cloud container host:
```bash
docker build -t adama-backend ./backend
docker run -d -p 8000:8000 --env-file .env adama-backend
```

On startup, the container automatically runs:
1. `python manage.py migrate --run-syncdb`
2. `python manage.py seed_departments` (seeds all 33 Adama City departments)
3. `python manage.py collectstatic --no-input`
4. `gunicorn config.wsgi:application --bind 0.0.0.0:8000`

---

## Step 4: Point Web & Mobile to Your New Backend URL

Once your new backend host gives you a public URL (e.g. `https://your-backend-domain/api/v1`):
1. **Web (`web/`)**: Set `VITE_API_URL=https://your-backend-domain/api/v1` in Vercel Environment Variables (and redeploy).
2. **Mobile (`mobile/`)**: Update `productionBaseUrl` in `mobile/lib/services/api_config.dart` and rebuild the APK (`flutter build apk --release`).
