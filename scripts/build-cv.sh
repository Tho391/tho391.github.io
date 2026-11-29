#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
cache=$(mktemp -d "${TMPDIR:-/tmp}/cv-cache.XXXXXX")
trap 'rm -rf "$cache"' EXIT
swift -module-cache-path "$cache" scripts/render-cv.swift cv/cv.md cv/Nguyen_Quang_Tho_Senior_iOS_Engineer.pdf
