#!/bin/bash
# Update Fabric patterns from upstream
# This script pulls the latest patterns from GitHub

set -e

FABRIC_SKILL_DIR="$(dirname "$0")/.."
FABRIC_REPO_DIR="$FABRIC_SKILL_DIR/fabric-repo"

echo "Updating Fabric patterns from upstream..."

cd "$FABRIC_SKILL_DIR"

# Remove old repo and clone fresh (shallow clone for speed)
if [ -d "$FABRIC_REPO_DIR" ]; then
    echo "Removing old patterns..."
    rm -rf "$FABRIC_REPO_DIR"
fi

echo "Cloning latest patterns from GitHub..."
git clone --depth 1 https://github.com/danielmiessler/fabric.git fabric-repo

# Count patterns
PATTERN_COUNT=$(ls -1 "$FABRIC_REPO_DIR/data/patterns" 2>/dev/null | wc -l | tr -d ' ')

echo ""
echo "Updated to $PATTERN_COUNT patterns"
echo "Patterns location: $FABRIC_REPO_DIR/data/patterns"
echo ""
echo "Patterns are now available for native Claude Code usage via /fabric skill."
