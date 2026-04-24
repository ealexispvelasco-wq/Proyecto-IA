#!/usr/bin/env bash
set -e

# Bootstrap Gradle if not present: download Gradle 7.6 binary distribution and use it
ROOT_DIR=$(cd "$(dirname "$0")"/.. && pwd)
WRAPPER_DIR="$ROOT_DIR/.gradle/wrapper/dists/gradle-7.6-bin"
BASE_GRADLE_DIR="$WRAPPER_DIR/gradle-7.6"
GRADLE_BIN="$BASE_GRADLE_DIR/bin/gradle"

if [ -x "$GRADLE_BIN" ]; then
  "$GRADLE_BIN" "$@"
  exit $?
fi

echo "Downloading Gradle 7.6..."
mkdir -p "$WRAPPER_DIR"
ZIP="$WRAPPER_DIR/gradle-7.6-bin.zip"
curl -L -o "$ZIP" https://services.gradle.org/distributions/gradle-7.6-bin.zip
unzip -q "$ZIP" -d "$WRAPPER_DIR"

# Copy wrapper jar if not present (wrapper JAR is part of the distribution under gradle-7.6/wrapper/gradle-wrapper.jar)
SRC_WRAPPER_JAR="$BASE_GRADLE_DIR/wrapper/gradle-wrapper.jar"
DST_WRAPPER_JAR="$ROOT_DIR/gradle/wrapper/gradle-wrapper.jar"
if [ -f "$SRC_WRAPPER_JAR" ] && [ ! -f "$DST_WRAPPER_JAR" ]; then
  mkdir -p "$(dirname "$DST_WRAPPER_JAR")"
  cp "$SRC_WRAPPER_JAR" "$DST_WRAPPER_JAR"
fi

"$GRADLE_BIN" "$@"
