#!/bin/sh
# Упаковка в .deb (запускается в контейнере golang, где есть dpkg-deb)
set -eu
PKG=syspulse
# Версия берётся из кода, чтобы не было рассинхронизации
VER=$(grep -oP 'const Version = "\K[0-9.]+' main.go)
# Каждый запуск CI даёт пакету уникальную ревизию (1.2.0-<номер запуска>),
# иначе Nexus получает другой файл под тем же именем и метаданные расходятся
DEB_VER="${VER}-${BUILD_NUMBER:-1}"
echo "Building ${PKG} ${DEB_VER}"
echo "${VER}" > dist/version.txt
echo "${DEB_VER}" > dist/deb-version.txt

ROOT=build/${PKG}_${DEB_VER}
rm -rf "${ROOT}"
mkdir -p "${ROOT}/DEBIAN" "${ROOT}/usr/bin"
install -m 755 dist/syspulse "${ROOT}/usr/bin/${PKG}"

cat > "${ROOT}/DEBIAN/control" <<EOT
Package: ${PKG}
Version: ${DEB_VER}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: DevOps Team <devops@example.com>
Description: Lightweight CLI tool for a system health snapshot
 Reads /proc and reports uptime, load average and memory info.
Depends: libc6 (>= 2.17)
EOT

DEB=dist/${PKG}_${DEB_VER}_amd64.deb
dpkg-deb --build --root-owner-group "${ROOT}" "${DEB}"
echo "---- dpkg -I ----"
dpkg -I "${DEB}"
echo "---- dpkg -c ----"
dpkg -c "${DEB}"
