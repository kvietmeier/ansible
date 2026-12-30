#!/bin/bash
# Sample elbencho NFS write — edit DEST as needed
set -euo pipefail
DEST="${1:-/lab/class/elbencho-sample}"
mkdir -p "$DEST"
elbencho -w -t 4 --iodepth 4 -b 1M -s 1G "${DEST}/file" --csvfile "${HOME}/output/elbencho-write.csv"
echo "CSV: ${HOME}/output/elbencho-write.csv"
