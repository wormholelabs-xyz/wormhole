#!/bin/bash
# PostgreSQL runs this once, when its data directory is empty.
set -euo pipefail
for database in participant validator; do
  psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d postgres -c "CREATE DATABASE $database"
done
