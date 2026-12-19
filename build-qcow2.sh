#!/bin/bash
# Erzeugt output/qcow2/disk.qcow2 aus localhost/almalinux-bootc-host:latest (bootc-image-builder, rootful).
set -euo pipefail
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run}
IMAGE=${IMAGE:-localhost/almalinux-bootc-host:latest}
BIB=${BIB:-quay.io/centos-bootc/bootc-image-builder:latest}
cd "$(dirname "$0")"
rm -rf output && mkdir -p output
podman run --rm --privileged --pull=newer --net=host \
  --security-opt label=type:unconfined_t \
  -v "$PWD/disk_config/disk.toml":/config.toml:ro \
  -v "$PWD/output":/output \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  "$BIB" --type qcow2 --use-librepo=True --rootfs=xfs "$IMAGE"
ls -lh output/qcow2/disk.qcow2
