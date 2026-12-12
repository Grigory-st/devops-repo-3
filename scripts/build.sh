#!/bin/sh
# Сборка статического бинарника под linux/amd64 (запускается в контейнере golang)
set -eu
mkdir -p dist
GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -ldflags="-s -w" -o dist/syspulse .
ls -lh dist/syspulse
