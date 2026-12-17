#!/usr/bin/env bash
# Despliega en torquelab.cerna.tech desde tu PC (pide contraseña SSH al servidor).
set -euo pipefail

# --- Configuración (ajústala si cambia tu VPS) ---
SSH_USER="${TORQUELAB_SSH_USER:-vps-devx}"
SSH_HOST="${TORQUELAB_SSH_HOST:-31.220.51.108}"
REMOTE_DIR="${TORQUELAB_REMOTE_DIR:-/opt/Projects/Calculadora-de-poleas}"
GIT_BRANCH="${TORQUELAB_GIT_BRANCH:-main}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [[ ! -f .git/config ]] && [[ ! -f "calculadora de poleas.html" ]]; then
  echo "Ejecuta este script desde la raíz del repo Calculadora-de-poleas."
  exit 1
fi

echo "→ Servidor: ${SSH_USER}@${SSH_HOST}"
echo "→ Ruta remota: ${REMOTE_DIR}"
echo "→ El servidor hace git pull de GitHub y copia el HTML al sitio."
echo
echo "Antes de continuar: sube tus cambios a GitHub (git push) desde esta PC."
read -r -p "¿Ya hiciste push a origin/${GIT_BRANCH}? [s/N] " confirm
case "${confirm,,}" in s|sí|si|y|yes) ;; *)
  echo "Cancelado. Haz git push y vuelve a ejecutar ./deploy.sh"
  exit 0
  ;;
esac
echo

ssh -o PreferredAuthentications=password,publickey \
  -o PubkeyAuthentication=yes \
  "${SSH_USER}@${SSH_HOST}" \
  "set -euo pipefail
cd $(printf '%q' "$REMOTE_DIR")
git pull origin $(printf '%q' "$GIT_BRANCH")
mkdir -p deploy/www
cp 'calculadora de poleas.html' deploy/www/index.html
chmod o+x . deploy 2>/dev/null || true
chmod -R o+rX deploy/www
echo ''
echo 'Listo: https://torquelab.cerna.tech/'"

echo "Despliegue terminado."