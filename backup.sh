#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
PASSFILE="$SCRIPT_DIR/rpsswd.txt"


export RESTIC_PASSWORD_FILE="$PASSFILE"

SNAP=/.snapshots/backup-now

cleanup() {
	echo "cleaning up"
	for i in root home rootuser srv log; do
		if btrfs subvolume show "$SNAP/$i" &>/dev/null; then
			btrfs subvolume delete "$SNAP/$i"
		fi
	done
	rm -rf "$SNAP/boot" "$SNAP/meta"
}

mkdir -p "$SNAP"

echo "snapshotting directories"
btrfs subvolume snapshot -r /         "$SNAP/root"
btrfs subvolume snapshot -r /home     "$SNAP/home"
btrfs subvolume snapshot -r /root     "$SNAP/rootuser"
btrfs subvolume snapshot -r /srv      "$SNAP/srv"
btrfs subvolume snapshot -r /var/log  "$SNAP/log"

echo "backing up boot"
mkdir -p "$SNAP/boot"
rsync -a /boot/ "$SNAP/boot/"

echo "backing up meta"
mkdir -p "$SNAP/meta"
btrfs subvolume list / > "$SNAP/meta/subvols.txt"
cp /etc/fstab "$SNAP/meta/fstab"
lsblk -f > "$SNAP/meta/lsblk.txt"

echo "running restic"
restic -r /mnt/matthew_backups/cachy_backup backup "$SNAP" --compression max \
	--exclude="*.autoortho-data/downloads/*" \
	--exclude="*/.cache/mozilla/*"

restic -r /mnt/matthew_backups/cachy_backup/ forget --prune --keep-daily 3 --keep-weekly 5 --keep-monthly 6 --keep-yearly 2
