#!/bin/bash
set -e

MOODLE_ROOT="/var/www/html"
PIX_DIR="${MOODLE_ROOT}/theme/boost/pix"
TPL_DIR="${MOODLE_ROOT}/theme/boost/templates"
STYLE_DIR="${MOODLE_ROOT}/theme/boost/style"

mkdir -p "${PIX_DIR}" "${TPL_DIR}" "${STYLE_DIR}"

cp /opt/crisol-theme/assets/fondo-moodle-pc.jpg "${PIX_DIR}/fondo-moodle-pc.jpg"
cp /opt/crisol-theme/assets/fondo-moodle-smartphone.jpg "${PIX_DIR}/fondo-moodle-smartphone.jpg"
cp /opt/crisol-theme/login.mustache "${TPL_DIR}/login.mustache"
cp /opt/crisol-theme/crisol_moodle.css "${STYLE_DIR}/crisol_moodle.css"

if ! grep -q "crisol_moodle.css" "${STYLE_DIR}/moodle.css" 2>/dev/null; then
  printf '\n@import url("/theme/boost/style/crisol_moodle.css");\n' >> "${STYLE_DIR}/moodle.css"
fi

chown -R www-data:www-data "${PIX_DIR}" "${TPL_DIR}" "${STYLE_DIR}"

if [ -f "${MOODLE_ROOT}/config.php" ] && [ -f "${MOODLE_ROOT}/admin/cli/purge_caches.php" ]; then
  php "${MOODLE_ROOT}/admin/cli/purge_caches.php" || true
fi

echo "Tema Amanecer Andino aplicado correctamente."
