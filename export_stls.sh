#!/usr/bin/env bash
set -euo pipefail

# Exports wheel/top/bottom as separate STL files into a timestamped folder.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +"%Y-%m-%d_%H-%M-%S")"
OUT_DIR="${SCRIPT_DIR}/stl_exports/${TIMESTAMP}"

if ! command -v openscad >/dev/null 2>&1; then
  echo "Error: 'openscad' not found in PATH." >&2
  echo "Install OpenSCAD (CLI) and retry." >&2
  exit 1
fi

mkdir -p "${OUT_DIR}"

echo "Exporting STLs to: ${OUT_DIR}"

openscad --render -o "${OUT_DIR}/wheel_${TIMESTAMP}.stl"  "${SCRIPT_DIR}/wheel.scad"
openscad --render -o "${OUT_DIR}/top_${TIMESTAMP}.stl"    "${SCRIPT_DIR}/top.scad"
openscad --render -o "${OUT_DIR}/bottom_${TIMESTAMP}.stl" "${SCRIPT_DIR}/bottom.scad"

echo "Done."
