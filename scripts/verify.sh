#!/bin/bash
# Проверка установки пакета через apt в чистом ubuntu:22.04
set -euo pipefail

echo "deb [trusted=yes] http://${NEXUS_HOST}:8081/repository/syspulse/ ${APT_DIST} ${APT_COMPONENT}" \
  > /etc/apt/sources.list.d/syspulse.list

# Nexus генерирует метаданные не мгновенно, поэтому несколько попыток
ok=0
for i in 1 2 3 4 5; do
  echo "Attempt $i: apt-get update && apt-get install syspulse=${DEB_VERSION}"
  if apt-get update && apt-get install -y "syspulse=${DEB_VERSION}"; then
    ok=1
    break
  fi
  sleep 10
done
[ "$ok" = "1" ] || { echo "syspulse was not installed from Nexus"; exit 1; }

echo "---- package info ----"
dpkg -s syspulse | grep -E "^(Package|Version|Architecture)"
dpkg -s syspulse | grep -q "^Version: ${DEB_VERSION}$"
echo "---- run app ----"
syspulse --version | tee /tmp/v
grep -q "${EXPECTED_VERSION}" /tmp/v
syspulse
