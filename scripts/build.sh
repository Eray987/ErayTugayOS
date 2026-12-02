
#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILDROOT_DIR="$PROJECT_DIR/.build/buildroot"
COMMIT="$(cat "$PROJECT_DIR/configs/buildroot.commit")"

if [ -e "$BUILDROOT_DIR" ]; then
    echo "Build directory already exists. Aborting."
    exit 1
fi

mkdir -p "$PROJECT_DIR/.build"

echo "Downloading Buildroot..."

git clone https://gitlab.com/buildroot.org/buildroot.git "$BUILDROOT_DIR"

cd "$BUILDROOT_DIR"
git checkout "$COMMIT"

echo "Preparing configurations..."

mkdir -p board/raif/myos/rootfs-overlay

cp -a "$PROJECT_DIR/rootfs-overlay/." board/raif/myos/rootfs-overlay/

cp "$PROJECT_DIR/configs/buildroot.config" .config
cp "$PROJECT_DIR/configs/linux.config" board/pc/linux.config
cp "$PROJECT_DIR/configs/grub-efi.cfg" board/pc/grub-efi.cfg
cp "$PROJECT_DIR/configs/genimage-efi.cfg" board/pc/genimage-efi.cfg

cp "$PROJECT_DIR/scripts/post-build.sh" board/pc/post-build.sh
cp "$PROJECT_DIR/scripts/post-image-efi.sh" board/pc/post-image-efi.sh

mkdir -p board/pc/patches/linux

cp "$PROJECT_DIR/configs/linux.hash" board/pc/patches/linux/
cp "$PROJECT_DIR/kernel/patches/"*.patch board/pc/patches/linux/

sed -i '/^BR2_DEFCONFIG=/d' .config

echo "Build environment prepared."


echo "Building toolchain and Linux kernel..."

echo "Set a root password for your operating system."

read -r -s -p "Root password: " ROOT_PASSWORD
echo

if [ -z "$ROOT_PASSWORD" ]; then
    echo "Error: Password cannot be empty."
    exit 1
fi

ROOT_HASH="$(openssl passwd -6 -stdin <<< "$ROOT_PASSWORD")"
unset ROOT_PASSWORD

sed -i "s|^BR2_TARGET_GENERIC_ROOT_PASSWD=.*|BR2_TARGET_GENERIC_ROOT_PASSWD=\"$ROOT_HASH\"|" .config

unset ROOT_HASH

make olddefconfig
make toolchain
make linux

echo "Compiling custom kernel module..."

KERNEL_DIR="$BUILDROOT_DIR/output/build/linux-6.12.47"
CROSS_COMPILE="$BUILDROOT_DIR/output/host/bin/x86_64-buildroot-linux-gnu-"

MODULE_DIR="$BUILDROOT_DIR/custom-module"

mkdir -p "$MODULE_DIR"
cp "$PROJECT_DIR/kernel/module/"* "$MODULE_DIR/"

make -C "$KERNEL_DIR" \
    ARCH=x86_64 \
    CROSS_COMPILE="$CROSS_COMPILE" \
    M="$MODULE_DIR" modules

echo "Compiling system call test program..."

OVERLAY_DIR="$BUILDROOT_DIR/board/raif/myos/rootfs-overlay"

"${CROSS_COMPILE}gcc" \
    "$PROJECT_DIR/kernel/syscall/test-hello-kernel.c" \
    -o "$OVERLAY_DIR/usr/bin/test-hello-kernel"

mkdir -p "$OVERLAY_DIR/usr/lib/modules"

cp "$MODULE_DIR/raif_module.ko" \
    "$OVERLAY_DIR/usr/lib/modules/"

echo "Building final operating system image..."

make

echo "Build completed."
echo "Disk image: $BUILDROOT_DIR/output/images/disk.img"
