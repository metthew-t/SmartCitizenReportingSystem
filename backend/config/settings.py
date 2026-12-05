import os
from pathlib import Path

# Build paths inside the project like this: BASE_DIR / 'subdir'.
BASE_DIR = Path(__file__).resolve().parent.parent

import environ
import dj_database_url

env = environ.Env()
# Read .env if it exists
environ.Env.read_env(os.path.join(BASE_DIR, '.env'))

SECRET_KEY = env('SECRET_KEY', default='django-insecure-replace-this-in-production')

DEBUG = env.bool('DEBUG', default=False)

ALLOWED_HOSTS = env.list('ALLOWED_HOSTS', default=['*'])

# Application definition
INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    
    # Third-party apps
    'rest_framework',
    'corsheaders',

    # Local apps
    'core',
    'api',
    'accounts',
]

MIDDLEWARE = [
    'corsheaders.middleware.CorsMiddleware',
    'django.middleware.security.SecurityMiddleware',
    'whitenoise.middleware.WhiteNoiseMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
]

ROOT_URLCONF = 'config.urls'

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
            ],
        },
    },
]

WSGI_APPLICATION = 'config.wsgi.application'

# Database
# https://docs.djangoproject.com/en/4.2/ref/settings/#databases
# Supports Supabase PostgreSQL (Transaction Pooler :6543, Session Pooler :5432, Direct :5432)
_database_url = env('DATABASE_URL', default=None) or env('SUPABASE_DB_URL', default=None)
if _database_url:
    _is_supabase = 'supabase.' in _database_url
    _is_tx_pooler = ':6543/' in _database_url or 'pgbouncer=true' in _database_url.lower()
    _ssl_required = env.bool('DB_SSL_REQUIRE', default=_is_supabase)
    _conn_max_age = 0 if _is_tx_pooler else env.int('DB_CONN_MAX_AGE', default=600)

    DATABASES = {
        'default': dj_database_url.parse(
            _database_url,
            conn_max_age=_conn_max_age,
            ssl_require=_ssl_required,
        )
    }
    if _is_supabase or _is_tx_pooler or env.bool('DISABLE_SERVER_SIDE_CURSORS', default=False):
        DATABASES['default']['DISABLE_SERVER_SIDE_CURSORS'] = True
else:
    _db_host = env('DB_HOST', default='localhost')
    _is_supabase_host = 'supabase.' in _db_host
    _db_port = env('DB_PORT', default='5432')
    _is_tx_pooler = str(_db_port) == '6543'
    _db_config = {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': env('DB_NAME', default='adama_reports_db'),
        'USER': env('DB_USER', default='postgres'),
        'PASSWORD': env('DB_PASSWORD', default='postgrespassword'),
        'HOST': _db_host,
        'PORT': _db_port,
        'CONN_MAX_AGE': 0 if _is_tx_pooler else env.int('DB_CONN_MAX_AGE', default=600),
    }
    if _is_supabase_host or env.bool('DB_SSL_REQUIRE', default=False):
        _db_config['OPTIONS'] = {'sslmode': env('DB_SSLMODE', default='require')}
        _db_config['DISABLE_SERVER_SIDE_CURSORS'] = True
    DATABASES = {'default': _db_config}

# Custom User Model
AUTH_USER_MODEL = 'accounts.User'

# Password validation
AUTH_PASSWORD_VALIDATORS = [
    {'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator',},
    {'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator',},
    {'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator',},
    {'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator',},
]

# REST Framework settings
REST_FRAMEWORK = {
    'DEFAULT_AUTHENTICATION_CLASSES': (
        'rest_framework_simplejwt.authentication.JWTAuthentication',
    ),
    'DEFAULT_PAGINATION_CLASS': 'rest_framework.pagination.PageNumberPagination',
    'PAGE_SIZE': 200,
}

from datetime import timedelta
SIMPLE_JWT = {
    'ACCESS_TOKEN_LIFETIME': timedelta(days=30),
    'REFRESH_TOKEN_LIFETIME': timedelta(days=90),
}

# Internationalization
LANGUAGE_CODE = 'en-us'
TIME_ZONE = 'UTC'
USE_I18N = True
USE_TZ = True

# Static files (CSS, JavaScript, Images)
STATIC_URL = 'static/'
STATIC_ROOT = os.path.join(BASE_DIR, 'staticfiles')
STATICFILES_STORAGE = 'whitenoise.storage.CompressedManifestStaticFilesStorage'

MEDIA_URL = '/media/'
MEDIA_ROOT = os.path.join(BASE_DIR, 'media')

# Default primary key field type
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'

# CORS Config
CORS_ALLOW_ALL_ORIGINS = True
CORS_ALLOW_CREDENTIALS = True
CORS_ALLOWED_ORIGINS = env.list(
    'CORS_ALLOWED_ORIGINS',
    default=[
        'https://smart-citizen-reporting-system.vercel.app',
        'http://localhost:5173',
        'http://localhost:3000',
        'http://127.0.0.1:5173',
    ],
)
CORS_ALLOWED_ORIGIN_REGEXES = [
    r"^https:\/\/.*\.vercel\.app$",
]
CORS_ALLOW_HEADERS = [
    'accept',
    'accept-encoding',
    'authorization',
    'content-type',
    'dnt',
    'origin',
    'user-agent',
    'x-csrftoken',
    'x-requested-with',
]

# Reverse-proxy HTTPS headers (Render / Railway / Nginx / Cloud Load Balancers)
SECURE_PROXY_SSL_HEADER = ('HTTP_X_FORWARDED_PROTO', 'https')
USE_X_FORWARDED_HOST = True

# ── Supabase Project Integration (Optional Storage / API Metadata) ───────────
SUPABASE_URL = env('SUPABASE_URL', default='')
SUPABASE_ANON_KEY = env('SUPABASE_ANON_KEY', default='')
SUPABASE_SERVICE_ROLE_KEY = env('SUPABASE_SERVICE_ROLE_KEY', default='')
SUPABASE_STORAGE_BUCKET = env('SUPABASE_STORAGE_BUCKET', default='report-media')

# ── TextBee SMS Gateway ────────────────────────────────────────────────────
TEXTBEE_API_KEY = env('TEXTBEE_API_KEY', default='')
TEXTBEE_DEVICE_ID = env('TEXTBEE_DEVICE_ID', default='')  # optional – uses default device when blank
OTP_EXPIRY_MINUTES = env.int('OTP_EXPIRY_MINUTES', default=10)

# ── Firebase Cloud Messaging ───────────────────────────────────────────────
FIREBASE_SERVER_KEY = env('FIREBASE_SERVER_KEY', default='')

# ── Telegram Bot Integration ───────────────────────────────────────────────
# Set TELEGRAM_BOT_TOKEN in your hosting environment variables (from @BotFather)
TELEGRAM_BOT_TOKEN = env('TELEGRAM_BOT_TOKEN', default='')


AUTHENTICATION_BACKENDS = [
    'accounts.backends.EmailOrPhoneModelBackend',
    'django.contrib.auth.backends.ModelBackend',
]

