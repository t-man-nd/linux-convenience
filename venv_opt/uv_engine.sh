#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") [-p PYTHON_VERSION] [-n PROJECT_NAME] [-d PROJECT_DIR] [-h]

Options:
  -p VERSION   Python version (e.g. 3.12). Leave blank for default.
  -n NAME      Project name. Leave blank or match dir name to use dir directly.
  -d DIR       Project directory path (default: current directory).
  -h, --help   Show this help message and exit.
EOF
}

PY_VER=""
PROJ_NAME=""
PROJ_DIR=""
HAS_P=0
HAS_N=0
HAS_D=0

if [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

while getopts ":p:n:d:h" opt; do
  case "$opt" in
    p) PY_VER="$OPTARG"; HAS_P=1 ;;
    n) PROJ_NAME="$OPTARG"; HAS_N=1 ;;
    d) PROJ_DIR="$OPTARG"; HAS_D=1 ;;
    h) usage; exit 0 ;;
    :) echo "Error: Option -$OPTARG requires an argument." >&2; usage >&2; exit 1 ;;
    \?) echo "Error: Invalid option -$OPTARG." >&2; usage >&2; exit 1 ;;
  esac
done

if ! command -v uv >/dev/null 2>&1; then
  echo "Error: 'uv' command not found. Install it with:" >&2
  echo "  curl -LsSf https://astral.sh/uv/install.sh | sh" >&2
  exit 1
fi

if [ -t 0 ]; then
  [ "$HAS_P" -eq 0 ] && read -rp "Python version (e.g. 3.12, leave blank for default): " PY_VER
  [ "$HAS_N" -eq 0 ] && read -rp "Project name (leave blank for current/target dir): " PROJ_NAME
  [ "$HAS_D" -eq 0 ] && read -rp "Project directory path (leave blank for current dir): " PROJ_DIR
fi

PROJ_DIR="${PROJ_DIR:-.}"
case "$PROJ_DIR" in
  "~") PROJ_DIR="$HOME" ;;
  "~/"*) PROJ_DIR="$HOME/${PROJ_DIR#\~/}" ;;
esac

if [ ! -d "$PROJ_DIR" ]; then
  echo "Error: Directory '$PROJ_DIR' does not exist." >&2
  exit 1
fi
PROJ_DIR="$(cd "$PROJ_DIR" && pwd)"

if [[ "$PROJ_NAME" == *"/"* ]]; then
  echo "Error: Project name '$PROJ_NAME' must not contain '/'." >&2
  exit 1
fi

if [ -z "$PROJ_NAME" ] || [ "$PROJ_NAME" = "$(basename "$PROJ_DIR")" ]; then
  TARGET_DIR="$PROJ_DIR"
else
  TARGET_DIR="$PROJ_DIR/$PROJ_NAME"
  mkdir -p "$TARGET_DIR"
fi

cd "$TARGET_DIR"
echo "Working in: $TARGET_DIR"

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

echo "Done! Run your code with: cd $TARGET_DIR && uv run <script.py>"
