#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="${TARGET_DIR:-/Users/kashifnaseem/projects/webstarts/webstarts/library}"
REMOTE_DEPLOY="${REMOTE_DEPLOY:-1}"
SSH_KEY_PATH="${SSH_KEY_PATH:-$HOME/projects/key_files/Webstarts_ec2_webserver.pem}"
REMOTE_DEST="${REMOTE_DEST:-ubuntu@18.223.45.107:/home/kashif/webstarts/library/}"
DOCKER_BIN="${DOCKER_BIN:-docker}"
DOCKER_IMAGE="${DOCKER_IMAGE:-bootstrap-material-design-publish}"

cd "$ROOT_DIR"

# ------------------------------------------------------------------
# Step 1 — Build inside Docker (no host Node dependency)
# ------------------------------------------------------------------
echo "Building Docker image (if needed)..."
"$DOCKER_BIN" build -t "$DOCKER_IMAGE" .

echo "Running grunt dist inside Docker..."
"$DOCKER_BIN" run --rm \
  -v "$ROOT_DIR:/work" \
  -w /work \
  "$DOCKER_IMAGE" \
  sh -c "npm install --ignore-scripts && bower install --allow-root && ./node_modules/.bin/grunt --force dist"

# ------------------------------------------------------------------
# Step 2 — Copy generated files to target library
# ------------------------------------------------------------------
mkdir -p "$TARGET_DIR"

cp "$ROOT_DIR/dist/css/bootstrap-material-design-designer.min.css" "$TARGET_DIR/bootstrap-material-design-designer.min.css"
cp "$ROOT_DIR/dist/css/bootstrap-material-design.min.css" "$TARGET_DIR/bootstrap-material-design.min.css"
cp "$ROOT_DIR/dist/css/editor-v3.min.css" "$TARGET_DIR/editor-v3.min.css"
cp "$ROOT_DIR/dist/css/ripples.min.css" "$TARGET_DIR/ripples.min.css"

echo "Published CSS files:"
echo "- $TARGET_DIR/bootstrap-material-design-designer.min.css"
echo "- $TARGET_DIR/bootstrap-material-design.min.css"
echo "- $TARGET_DIR/editor-v3.min.css"
echo "- $TARGET_DIR/ripples.min.css"

# ------------------------------------------------------------------
# Step 3 — Remote sync (optional)
# ------------------------------------------------------------------
if [[ "$REMOTE_DEPLOY" == "1" ]]; then
	if [[ ! -f "$SSH_KEY_PATH" ]]; then
		echo "Remote sync skipped: SSH key not found at $SSH_KEY_PATH"
	elif [[ ! -r "$SSH_KEY_PATH" ]]; then
		echo "Remote sync skipped: SSH key not readable at $SSH_KEY_PATH"
	else
		if rsync -Pav -e "ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -i $SSH_KEY_PATH" dist/css/*.min.css "$REMOTE_DEST"; then
			echo "Remote sync complete: $REMOTE_DEST"
		else
			echo "Remote sync failed; local publish completed."
		fi
	fi
else
	echo "Remote sync skipped (set REMOTE_DEPLOY=1 to enable)."
fi