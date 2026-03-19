#!/usr/bin/env bash
# Usage: ./install.sh [path/to/project]
# Defaults to current directory if no argument given.

PROJECT="${1:-.}"
AGENTS_DIR="$PROJECT/.claude/agents"

mkdir -p "$AGENTS_DIR/polymarket-api-expert/references"

cp polymarket-api-expert.md "$AGENTS_DIR/"
cp references/* "$AGENTS_DIR/polymarket-api-expert/references/"

echo "✓ Agent installed to $AGENTS_DIR"
echo "  • $AGENTS_DIR/polymarket-api-expert.md"
echo "  • $AGENTS_DIR/polymarket-api-expert/references/ (7 files)"
