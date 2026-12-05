#!/usr/bin/env bash
# exit on error
set -o errexit

cd backend

pip install -r requirements.txt

# PostGIS requires GDAL, Render native python env has some limitations but we will try.
# If GDAL is an issue on Render, user might need to use a Docker deployment.
# Apply version-controlled migrations, seed departments (idempotent), and collect static
python manage.py collectstatic --no-input
python manage.py migrate --run-syncdb
python manage.py seed_departments
