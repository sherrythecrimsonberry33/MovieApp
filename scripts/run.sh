#!/usr/bin/env bash
# Launches the AcmePlex customer or admin client from the packaged JAR (macOS / Linux).
#
# Usage (from the repository root, after ./scripts/build.sh):
#   JAVAFX_LIB=/path/to/javafx-sdk-22/lib ./scripts/run.sh           # customer client
#   JAVAFX_LIB=/path/to/javafx-sdk-22/lib ./scripts/run.sh --admin   # admin panel
set -euo pipefail

cd "$(dirname "$0")/.."

JAVAFX_LIB=${JAVAFX_LIB:-MovieReservationApp/lib/javafx-sdk-22/lib}
MAIN=frontend.MainEntryView
[ "${1:-}" = "--admin" ] && MAIN=frontend.AdminView

if [ ! -f dist/acmeplex.jar ]; then
  echo "dist/acmeplex.jar not found. Run ./scripts/build.sh first." >&2
  exit 1
fi

exec java --module-path "$JAVAFX_LIB" --add-modules javafx.controls,javafx.fxml,javafx.graphics \
     -cp "dist/acmeplex.jar:MovieReservationApp/lib/*" "$MAIN"
