# synex-chroot

Rescue chroot helper for Synex live systems. It prepares an installed Synex or Debian system under `/mnt` from a live session and enters it with chroot.

## What it does

- Mounts the target root filesystem: ext4, XFS or Btrfs
- Handles the default Synex Btrfs layout automatically: detects the `@` root subvolume and mounts `@home`, `@log` and `@snapshots` when present. A different root subvolume can be selected with `--btrfs-subvol`.
- Optionally mounts separate `/boot` and EFI partitions
- Bind-mounts `/dev`, `/proc`, `/sys` and `/run`
- Cleans up partially mounted targets when preparation fails

## Usage

Modes: `list`, `mount`, `enter`, `umount` and `status`.

    synex-chroot --help

The help output also documents common manual repair commands for GRUB, initramfs and APT.

## Build

    ./build.sh

## License

GPL-3.0-or-later. See `LICENSE`.