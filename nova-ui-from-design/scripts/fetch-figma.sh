#!/bin/bash
# Fetch Figma file data using Figma REST API
# Usage: ./fetch-figma.sh <file_key> [node_ids]

set -e

FIGMA_TOKEN="${FIGMA_ACCESS_TOKEN}"
FILE_KEY="$1"
NODE_IDS="$2"

if [ -z "$FIGMA_TOKEN" ]; then
  echo "Error: FIGMA_ACCESS_TOKEN environment variable not set"
  echo "Please set it in .env.local or .claude-plugin/settings.json"
  exit 1
fi

if [ -z "$FILE_KEY" ]; then
  echo "Usage: $0 <file_key> [node_ids]"
  echo "Example: $0 ABC123xyz"
  echo "Example: $0 ABC123xyz 1:2,1:3"
  exit 1
fi

# Fetch file data
if [ -z "$NODE_IDS" ]; then
  # Get entire file
  curl -s -H "X-Figma-Token: $FIGMA_TOKEN" \
    "https://api.figma.com/v1/files/$FILE_KEY"
else
  # Get specific nodes
  curl -s -H "X-Figma-Token: $FIGMA_TOKEN" \
    "https://api.figma.com/v1/files/$FILE_KEY/nodes?ids=$NODE_IDS"
fi
