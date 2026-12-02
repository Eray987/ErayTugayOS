
#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

DISK_IMAGE="${1:-$PROJECT_DIR/.build/buildroot/output/images/disk.img}"

EFI="/usr/share/OVMF/OVMF_CODE_4M.fd"

if [ ! -f "$DISK_IMAGE" ]; then
    echo "Error: Disk image not found."
    exit 1
fi

if [ ! -f "$EFI" ]; then
    echo "Error: OVMF firmware not found."
    exit 1
fi

qemu-system-x86_64 \
    -m 512 \
    -drive "if=pflash,format=raw,readonly=on,file=$EFI" \
    -drive "file=$DISK_IMAGE,format=raw" \
    -snapshot

