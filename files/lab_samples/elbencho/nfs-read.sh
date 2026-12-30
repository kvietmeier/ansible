#!/bin/bash
# Sample elbencho NFS read — run nfs-write.sh first (or point at existing files)
set -euo pipefail
DEST="${1:-/lab/class/elbencho-sample}"
elbencho -r -t 4 --iodepth 4 -b 1M -s 1G "${DEST}/file" --csvfile "${HOME}/output/elbencho-read.csv"
echo "CSV: ${HOME}/output/elbencho-read.csv"
