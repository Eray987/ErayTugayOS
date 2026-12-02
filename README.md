
# ErayTugayOS

A custom x86_64 Linux distribution built with Buildroot, featuring Linux kernel extensions, custom system utilities, and an EFI-based boot process.

## Project Overview

ErayTugayOS is an educational operating systems project designed to explore Linux kernel development, system programming, embedded Linux, and the interaction between kernel space and user space.

The project extends the existing Linux kernel rather than implementing an operating system from scratch.

## Key Features

- Custom Linux kernel based on version 6.12.47
- Custom system call (hello_kernel)
- Loadable Linux kernel module
- Custom kernel boot parameter (raif_debug)
- Custom kernel boot message
- EFI and GRUB bootloader configuration
- Custom ASCII boot banner
- Automated DHCP network configuration
- Custom system administration utilities
- Turkish Q keyboard configuration
- QEMU virtualization support

## Technologies

| Technology | Purpose |
|---|---|
| C | Kernel and system programming |
| Shell Scripting | System utilities and initialization |
| Linux 6.12.47 | Operating system kernel |
| Buildroot | Linux distribution build system |
| GCC 14.3.0 | Cross-compilation |
| BusyBox | User-space utilities |
| GRUB | Bootloader |
| UEFI | Boot environment |
| QEMU | Virtualization and testing |
| ext4 | Root filesystem |

## System Architecture

```mermaid
flowchart TD
    A[UEFI Firmware] --> B[GRUB Bootloader]
    B --> C[Custom Linux Kernel]
    C --> D[Root Filesystem]
    D --> E[BusyBox and Init Scripts]
    E --> F[User Space]
    F --> G[Custom System Utilities]
    F --> H[System Call Interface]
    H --> C
    C --> I[Loadable Kernel Module]
```

## Kernel Extensions

### 1. Custom System Call

A custom system call named `hello_kernel` was added to the x86_64 Linux system call table using system call number 548.

The implementation demonstrates:

- System call registration
- Kernel-space and user-space communication
- Input validation
- Buffer size validation
- Safe data transfer using copy_to_user()
- Kernel logging using printk()

Test command:

```bash
test-hello-kernel
```

Verified output:

```text
hello_kernel syscall was called
Hello from kernel
```

### 2. Custom Kernel Module

A loadable kernel module written in C demonstrates the Linux kernel module lifecycle.

Load the module:

```bash
insmod /usr/lib/modules/raif_module.ko
```

Check loaded modules:

```bash
lsmod
```

Unload the module:

```bash
rmmod raif_module
```

Verified kernel messages:

```text
raif_module loaded: Hello from ErayTugay kernel module!
raif_module unloaded: Goodbye from ErayTugay kernel module!
```

### 3. Custom Kernel Boot Parameter

The custom boot parameter `raif_debug=1` is registered using the Linux kernel __setup() mechanism.

Verification:

```bash
dmesg | grep raif_debug
```

Verified output:

```text
raif_debug set to 1
```

This feature demonstrates custom kernel command-line parameter handling.

### 4. Custom Kernel Boot Message

A custom message was added to the Linux kernel initialization code.

Verification:

```bash
dmesg | grep "Hello from kernel boot"
```

Verified output:

```text
ErayTugay custom kernel boot message: Hello from kernel boot!
```

## Custom System Utilities

| Command | Description |
|---|---|
| whoami-plus | Displays user, hostname, uptime and IP address |
| sysinfo | Displays kernel, CPU, architecture and memory information |
| netcheck | Displays network configuration and performs a connectivity check |
| bootlog | Displays recent kernel messages |
| safe-reboot | Custom reboot utility |
| test-hello-kernel | Tests the custom system call |

Example output:

```text
# whoami-plus

User: root
Hostname: ErayTugay
Uptime: 0 min
IP: 10.0.2.15
```

## Repository Structure

```text
ErayTugayOS/
├── configs/
├── kernel/
│   ├── module/
│   ├── syscall/
│   └── patches/
├── rootfs-overlay/
├── scripts/
│   ├── build.sh
│   ├── run-qemu.sh
│   ├── post-build.sh
│   └── post-image-efi.sh
├── docs/
├── screenshots/
├── licenses/
└── README.md
```

## Build Instructions

The repository includes an experimental build script intended to prepare the pinned Buildroot version, apply custom kernel patches, compile the kernel extensions, and generate a bootable disk image.

### Requirements

- Linux development environment
- Git
- GNU Make
- GCC
- OpenSSL
- Buildroot host dependencies
- Sufficient disk space
- Internet connection

Run:

```bash
bash scripts/build.sh
```

The script prompts the user to configure a local root password.

Expected disk image location:

```text
.build/buildroot/output/images/disk.img
```

Important: The automated build script has passed shell syntax validation but has not yet been verified through a complete clean build.

## Running with QEMU

Install QEMU and OVMF on a compatible Ubuntu environment:

```bash
sudo apt install qemu-system-x86 ovmf
```

Run an existing disk image:

```bash
bash scripts/run-qemu.sh /path/to/disk.img
```

The QEMU script uses snapshot mode to prevent guest disk changes from being written to the original disk image.

## Testing and Validation

The original operating system image was manually tested using QEMU.

| Feature | Status |
|---|---|
| EFI boot | Passed |
| GRUB bootloader | Passed |
| Linux kernel boot | Passed |
| Root login | Passed |
| Custom boot banner | Passed |
| Custom system call | Passed |
| Kernel module loading | Passed |
| Kernel module unloading | Passed |
| Custom boot parameter | Passed |
| Custom kernel boot message | Passed |
| whoami-plus | Passed |
| sysinfo | Passed |
| netcheck | Passed |
| bootlog | Passed |
| DHCP configuration | Passed |
| Writable root filesystem | Passed with rw boot parameter |
| D-Bus initialization | Passed with updated boot parameters |
| Kernel patch applicability | Passed |
| Automated clean build | Not yet verified |

## Known Limitations

- This is an educational project, not a production-ready Linux distribution.
- The automated build process requires further end-to-end testing.
- The updated login configuration and password-generation mechanism require validation in a fresh build.
- Occasional boot delays were observed when running QEMU inside VirtualBox.
- The custom kernel module and system call are educational demonstrations.
- The safe-reboot utility has not been independently tested.
- Hardware compatibility outside the tested virtual environment has not been verified.

## Learning Outcomes

This project provided practical experience in:

- Linux kernel compilation and customization
- System call implementation
- Kernel module development
- Kernel-space and user-space communication
- Cross-compilation
- Linux boot architecture
- Filesystem and disk image generation
- Network initialization
- Shell scripting
- Virtualization
- Kernel debugging and system testing

## License and Credits

This project is based on the Linux kernel and Buildroot.

Third-party components retain their respective licenses and copyright notices. Linux kernel modifications are subject to the applicable Linux kernel license.

Upstream projects:

- Linux: https://www.kernel.org/
- Buildroot: https://buildroot.org/
- BusyBox: https://busybox.net/
- QEMU: https://www.qemu.org/
- GRUB: https://www.gnu.org/software/grub/

## Author

Eray Tugay Akbas

Computer Engineering Student

Developed as an educational operating systems and Linux kernel programming project.
