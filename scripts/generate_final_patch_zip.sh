#!/usr/bin/env bash
set -euo pipefail

## Generate a patch ZIP containing the final PR artifacts ready for upload.
## Usage: ./scripts/generate_final_patch_zip.sh

TIMESTAMP=$(date +%Y%m%d%H%M%S)
ZIP_NAME="agent_demo_final_patch_${TIMESTAMP}.zip"
OUT_DIR="patches"
FILES=(
  PR_BODY.md
  README_DEMO_15MIN.md
  architecture_tour_mermaid.md
  docs/IEEE_Plataforma_Vacaciones.md
  docs/SlidesPowerPoint_Deck.md
  docs/PowerPoint_Deck_8-12.md
  docs/SlidesMermaid_PowerPoint.md
  scripts/demo_meeting.sh
  docs/postman/vacations_platform.postman_collection.json
  gateway-service/build.gradle
  agent-platform/build.gradle
  gradlew
  gradlew.bat
  gradle-wrapper.properties
  agent-platform/src/test/java/com/company/vacations/platform/PlatformEngineTest.java
  gateway-service/src/test/java/com/company/vacations/gateway/GatewayIntegrationTest.java
)

mkdir -p "$OUT_DIR"

echo "Collecting final patch files into $OUT_DIR/$ZIP_NAME..."
if command -v zip >/dev/null 2>&1; then
  zip -r "$OUT_DIR/$ZIP_NAME" "${FILES[@]}" >/dev/null
else
  echo "zip not found, falling back to tar.gz"
  tar -czf "$OUT_DIR/agent_demo_final_patch_${TIMESTAMP}.tar.gz" "${FILES[@]}" --exclude='**/node_modules' >/dev/null
  echo "Tarball created: $OUT_DIR/agent_demo_final_patch_${TIMESTAMP}.tar.gz"
  exit 0
fi

echo "Patch ZIP created: $OUT_DIR/$ZIP_NAME"
echo "Done. Upload this ZIP as a PR attachment and refer to PR_BODY.md in the PR description."
