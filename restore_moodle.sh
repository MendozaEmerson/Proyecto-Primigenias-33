#!/bin/bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Uso: ./restore_moodle.sh <URL_DEL_CAMPUS>"
  echo "Ejemplo con IP:      ./restore_moodle.sh http://62.169.28.48:8085"
  echo "Ejemplo con dominio: ./restore_moodle.sh https://campus.tudominio.com"
  exit 1
fi

TARGET_URL="${1%/}"

echo "========================================="
echo "Restaurando Moodle para: ${TARGET_URL}"
echo "========================================="

echo "1. Deteniendo contenedores previos de Moodle..."
docker compose -f docker-compose.prod.yml stop crisol-moodle-app crisol-moodle-db || true
docker compose -f docker-compose.prod.yml rm -f crisol-moodle-app crisol-moodle-db || true

echo "2. Compilando imagen de Moodle y resolviendo volúmenes de Docker..."
docker compose -f docker-compose.prod.yml build crisol-moodle-app
docker compose -f docker-compose.prod.yml up --no-start crisol-moodle-db crisol-moodle-app

APP_VOL=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/www/html"}}{{.Name}}{{end}}{{end}}' crisol-moodle-app)
DATA_VOL=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/www/moodledata"}}{{.Name}}{{end}}{{end}}' crisol-moodle-app)
DB_VOL=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/lib/mysql"}}{{.Name}}{{end}}{{end}}' crisol-moodle-db)

echo "   Volumen app:  ${APP_VOL}"
echo "   Volumen data: ${DATA_VOL}"
echo "   Volumen db:   ${DB_VOL}"

echo "3. Recreando volúmenes limpios..."
docker compose -f docker-compose.prod.yml rm -f crisol-moodle-app crisol-moodle-db || true
docker volume rm "${APP_VOL}" "${DATA_VOL}" "${DB_VOL}" || true
docker volume create "${APP_VOL}" >/dev/null
docker volume create "${DATA_VOL}" >/dev/null

echo "4. Extrayendo código y moodledata desde los backups..."
docker run --rm -v "${APP_VOL}:/volume" -v "$(pwd):/backup" ubuntu tar xzf /backup/moodle_code_backup.tar.gz -C /volume
docker run --rm -v "${DATA_VOL}:/volume" -v "$(pwd):/backup" ubuntu tar xzf /backup/moodledata_backup.tar.gz -C /volume

echo "5. Actualizando config.php con credenciales y URL (${TARGET_URL})..."
docker run --rm -v "${APP_VOL}:/volume" ubuntu bash -c "
  sed -i \"/dbhost/ s|'mariadb'|'crisol-moodle-db'|\" /volume/config.php
  sed -i 's|crisol_moodle_pass_2026|CrisolMoodleDBPass2026!|g' /volume/config.php
  sed -i 's|http://localhost:8085|${TARGET_URL}|g' /volume/config.php
  sed -i 's|http://194\.163\.144\.149:8085|${TARGET_URL}|g' /volume/config.php
"

echo "6. Iniciando MariaDB..."
docker compose -f docker-compose.prod.yml up -d crisol-moodle-db
echo "   Esperando a que MariaDB complete su inicialización y acepte conexiones..."
DB_READY=0
for i in $(seq 1 45); do
  if docker exec crisol-moodle-db mysql -h 127.0.0.1 -u moodleuser -pCrisolMoodleDBPass2026! -e "SELECT 1;" >/dev/null 2>&1; then
    DB_READY=1
    break
  fi
  sleep 2
done
if [ "${DB_READY}" -ne 1 ]; then
  echo "ERROR: MariaDB no respondió a tiempo con moodleuser."
  exit 1
fi

echo "7. Restaurando base de datos de Moodle..."
docker exec -i crisol-moodle-db sh -c "mysql -h 127.0.0.1 -u moodleuser -pCrisolMoodleDBPass2026! moodle" < moodle_db_backup.sql

echo "8. Iniciando Moodle..."
docker compose -f docker-compose.prod.yml up -d crisol-moodle-app
sleep 8

echo "9. Reemplazando URLs en la base de datos y aplicando tema Amanecer Andino..."
docker exec crisol-moodle-app php admin/tool/replace/cli/replace.php --non-interactive --search="http://localhost:8085" --replace="${TARGET_URL}" || true
docker exec crisol-moodle-app php admin/tool/replace/cli/replace.php --non-interactive --search="http://194.163.144.149:8085" --replace="${TARGET_URL}" || true
docker exec crisol-moodle-app /opt/crisol-theme/apply_login_theme.sh

echo "========================================="
echo "Migración de Moodle completada."
echo "Acceso Campus: ${TARGET_URL}"
echo "========================================="
