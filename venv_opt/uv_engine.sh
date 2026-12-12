#!/usr/bin/env bash
set -euo pipefail

read -rp "Python version (e.g. 3.12, leave blank for default): " PY_VER
read -rp "Project name: " PROJ_NAME
read -rp "Project directory path (where requirements.txt is located, leave blank for current dir): " PROJ_DIR

PROJ_DIR="${PROJ_DIR:-.}"
TARGET_DIR="$PROJ_DIR/$PROJ_NAME"

if [ ! -d "$TARGET_DIR" ]; then
  if [ -f "$PROJ_DIR/requirements.txt" ] && [ "$PROJ_NAME" = "$(basename "$PROJ_DIR")" ]; then
    TARGET_DIR="$PROJ_DIR"
  else
    mkdir -p "$TARGET_DIR"
  fi
fi

cd "$TARGET_DIR"
echo "Working in: $(pwd)"

if [ -n "$PY_VER" ]; then
  uv venv --python "$PY_VER"
else
  uv venv
fi

REQ_FILE=""
if [ -f "requirements.txt" ]; then
  REQ_FILE="requirements.txt"
elif [ -f "$PROJ_DIR/requirements.txt" ]; then
  REQ_FILE="$PROJ_DIR/requirements.txt"
fi

if [ -n "$REQ_FILE" ]; then
  echo "Found $REQ_FILE. Installing dependencies..."
  uv pip install -r "$REQ_FILE"
else
  echo "No requirements.txt found. Skipping dependency installation."
fi

echo "Done! Run your code with: uv run <script.py>"
