#!/bin/bash
set -e

MOODLE_ROOT="/var/www/html"
ROOT_PIX="${MOODLE_ROOT}/pix"
BOOST_PIX="${MOODLE_ROOT}/theme/boost/pix"
TPL_DIR="${MOODLE_ROOT}/theme/boost/templates"
STYLE_DIR="${MOODLE_ROOT}/theme/boost/style"

mkdir -p "${ROOT_PIX}" "${BOOST_PIX}" "${TPL_DIR}" "${STYLE_DIR}"

cp /opt/crisol-theme/assets/fondo-moodle-pc.jpg "${ROOT_PIX}/fondo-moodle-pc.jpg"
cp /opt/crisol-theme/assets/fondo-moodle-smartphone.jpg "${ROOT_PIX}/fondo-moodle-smartphone.jpg"
cp /opt/crisol-theme/assets/fondo-moodle-pc.jpg "${BOOST_PIX}/fondo-moodle-pc.jpg"
cp /opt/crisol-theme/assets/fondo-moodle-smartphone.jpg "${BOOST_PIX}/fondo-moodle-smartphone.jpg"
cp /opt/crisol-theme/login.mustache "${TPL_DIR}/login.mustache"
cp /opt/crisol-theme/crisol_moodle.css "${STYLE_DIR}/crisol_moodle.css"

chown -R www-data:www-data "${ROOT_PIX}" "${BOOST_PIX}" "${TPL_DIR}" "${STYLE_DIR}"

if [ -f "${MOODLE_ROOT}/config.php" ] && [ -f "${MOODLE_ROOT}/admin/cli/purge_caches.php" ]; then
  php "${MOODLE_ROOT}/admin/cli/purge_caches.php" || true
fi

echo "Tema Amanecer Andino aplicado correctamente."
