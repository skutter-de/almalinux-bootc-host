# AlmaLinux-bootc-Docker-Host fuer Proxmox: Provisionierung ausschliesslich per cloud-init (NoCloud/Proxmox-Drive).
# BASE wird von build.sh auf den Digest der x86-64-v2-Variante aufgeloest (pve1/nuc haben kein AVX2;
# das Manifest-Tag :10 liefert bei podman sonst die v3-Variante -> "CPU does not support x86-64-v3").
ARG BASE=quay.io/almalinuxorg/almalinux-bootc:10

FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

FROM ${BASE}
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh
RUN bootc container lint
