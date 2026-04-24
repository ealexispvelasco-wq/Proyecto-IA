#!/usr/bin/env bash
set -euo pipefail

# Package the final PR patch set into a zip for manual upload.
# This collects the final artifacts: README, PR body, diagrams, tests, docs, and wrappers.

OUT_DIR="${OUT_DIR:-patches}"
TIMESTAMP=$(date +%Y%m%d%H%M%S)
ZIP_NAME="agent_demo_final_patch_${TIMESTAMP}.zip"
mkdir -p "$OUT_DIR"

echo "Collecting patch files into $OUT_DIR/ $ZIP_NAME"
FILES=(
  PR_BODY.md
  README_DEMO_15MIN.md
  architecture_tour_mermaid.md
  docs/IEEE_Plataforma_Vacaciones.md
  docs/architecture_MERMAID.md
  docs/SlidesPowerPoint_Deck.md
  docs/PowerPoint_Deck_8-12.md
  docs/SlidesMermaid_PowerPoint.md
  scripts/demo_meeting.sh
  docs/postman/vacations_platform.postman_collection.json
  agent-platform/src/test/java/com/company/vacations/platform/PlatformEngineTest.java
  gateway-service/src/test/java/com/company/vacations/gateway/GatewayIntegrationTest.java
  gateway-service/build.gradle
  agent-platform/build.gradle
  gradlew
  gradlew.bat
  gradle-wrapper.properties
)

zip -r "$ZIP_NAME" "${FILES[@]}" 2>/dev/null || tar -czf "${ZIP_NAME%.zip}.tar.gz" -C . "${FILES[@]}" >/dev/null
mv "$ZIP_NAME" "$OUT_DIR/"

echo "Created patch archive: $OUT_DIR/$ZIP_NAME"
echo "You can upload this file to GitHub as the PR attachment or attach it to a PR body if desired."
