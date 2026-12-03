#!/usr/bin/env bash
# Compiles AcmePlex, runs the JUnit suite and packages a runnable JAR (macOS / Linux).
#
# Usage (from the repository root):
#   JAVAFX_LIB=/path/to/javafx-sdk-22/lib ./scripts/build.sh
#   SKIP_TESTS=1 JAVAFX_LIB=/path/to/javafx-sdk-22/lib ./scripts/build.sh
#
# The repository bundles the Windows JavaFX SDK 13 only. On macOS/Linux download the
# JavaFX SDK for your platform from https://gluonhq.com/products/javafx/ and point
# JAVAFX_LIB at its "lib" folder.
set -euo pipefail

cd "$(dirname "$0")/.."

APP=MovieReservationApp
LIB=$APP/lib
OUT=out
DIST=dist
MODULES=javafx.controls,javafx.fxml,javafx.graphics
JAVAFX_LIB=${JAVAFX_LIB:-$LIB/javafx-sdk-22/lib}

if [ ! -d "$JAVAFX_LIB" ]; then
  echo "JavaFX SDK not found at '$JAVAFX_LIB'. Set JAVAFX_LIB=<path-to-javafx-sdk>/lib." >&2
  exit 1
fi

CP="$LIB/*:$JAVAFX_LIB/*"

echo "==> Cleaning output folders"
rm -rf "$OUT" "$DIST"
mkdir -p "$OUT/classes" "$OUT/test-classes" "$DIST"

echo "==> Compiling application sources"
find "$APP/src" -name '*.java' > "$OUT/sources.txt"
javac -encoding UTF-8 -d "$OUT/classes" --module-path "$JAVAFX_LIB" --add-modules "$MODULES" \
      -cp "$CP" @"$OUT/sources.txt"

if [ -z "${SKIP_TESTS:-}" ]; then
  echo "==> Compiling tests"
  javac -encoding UTF-8 -d "$OUT/test-classes" -cp "$OUT/classes:$CP" "$APP"/tests/*.java

  echo "==> Running JUnit suite"
  TEST_CP="$OUT/classes:$OUT/test-classes:$LIB/mysql-connector-j-9.1.0.jar:$LIB/javax.mail.jar"
  TEST_CP="$TEST_CP:$LIB/itextpdf-5.5.13.4.jar:$LIB/jakarta.activation-1.2.2.jar"
  TEST_CP="$TEST_CP:$JAVAFX_LIB/javafx.base.jar:$JAVAFX_LIB/javafx.graphics.jar:$JAVAFX_LIB/javafx.controls.jar"
  java -jar "$LIB/junit-platform-console-standalone-1.11.3.jar" execute \
       --class-path "$TEST_CP" --scan-class-path --disable-banner --details=tree \
    || echo "WARNING: some tests failed (see report above). Packaging continues." >&2
fi

echo "==> Packaging $DIST/acmeplex.jar"
jar --create --file "$DIST/acmeplex.jar" --main-class frontend.MainEntryView -C "$OUT/classes" .

echo "Build complete. Launch with: JAVAFX_LIB=$JAVAFX_LIB ./scripts/run.sh"
