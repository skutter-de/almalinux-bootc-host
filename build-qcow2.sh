#!/bin/bash
# Erzeugt output/qcow2/disk.qcow2 aus $IMAGE (bootc-image-builder, rootful).
# Der Image-Name wird im fertigen System als Update-Quelle eingetragen. Fuer Systeme, die sich selbst aktualisieren sollen,
# daher das GHCR-Image bauen (vorher `podman pull ghcr.io/skutter-de/almalinux-bootc-host:latest`), nicht das lokale.
set -euo pipefail
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run}
IMAGE=${IMAGE:-ghcr.io/skutter-de/almalinux-bootc-host:latest}
# Letzte bootc-image-builder-Version auf CentOS-Stream-9-Basis (x86-64-v2). Spaetere :latest-Builds (seit 2026-10-15) sind
# CentOS-Stream-10-basiert und brauchen x86-64-v3 -> laufen auf pve1/nuc nicht ("Fatal glibc error").
BIB=${BIB:-localhost/bootc-image-builder:cs9-v2}
cd "$(dirname "$0")"
rm -rf output && mkdir -p output
podman run --rm --privileged --pull=never --net=host \
  --security-opt label=type:unconfined_t \
  -v "$PWD/disk_config/disk.toml":/config.toml:ro \
  -v "$PWD/output":/output \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  "$BIB" --type qcow2 --use-librepo=True --rootfs=xfs "$IMAGE"
ls -lh output/qcow2/disk.qcow2
