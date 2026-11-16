#!/bin/sh
set -u

ENVIRONMENT="${1:?Falta el ambiente: test o prod}"
VERSION="${2:?Falta la versión esperada}"
TARGET_URL="https://api.9521.com.ar/atuel-${ENVIRONMENT}/version"

i=0
while [ "$i" -lt 6 ]; do
  echo "Comprobando $TARGET_URL; versión esperada: $VERSION"

  if curl -fsS --connect-timeout 5 --max-time 10 "$TARGET_URL" |
     grep -Fq "\"version\":\"${VERSION}\""; then
    echo "Smoke test OK"
    exit 0
  fi

  i=$((i + 1))
  if [ "$i" -lt 6 ]; then
    sleep 20
  fi
done

echo "Smoke test FAIL"
exit 1