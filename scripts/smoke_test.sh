#!/bin/sh
set -u

ENVIRONMENT="${1:?Falta el ambiente: test o prod}"
VERSION="${2:?Falta la versión esperada}"
TARGET_URL="https://api.9521.com.ar/atuel-${ENVIRONMENT}/version"
INTENTOS="${INTENTOS:-6}"
ESPERA="${ESPERA:-20}"

i=1
while [ "$i" -le "$INTENTOS" ]; do
  echo "Intento $i de $INTENTOS: $TARGET_URL, versión esperada $VERSION"
  if RESPUESTA=$(curl -fsS --connect-timeout 5 --max-time 10 "$TARGET_URL" 2>&1); then
    if echo "$RESPUESTA" | grep -Fq "\"version\":\"${VERSION}\""; then
      echo "Smoke test OK"
      exit 0
    fi
    MOTIVO="la API responde otra versión: $RESPUESTA"
  else
    MOTIVO="la API no responde o respondió con error: $RESPUESTA"
  fi
  echo "  $MOTIVO"
  if [ "$i" -lt "$INTENTOS" ]; then
    sleep "$ESPERA"
  fi
  i=$((i + 1))
done

echo "Smoke test FAIL: $MOTIVO"
exit 1
