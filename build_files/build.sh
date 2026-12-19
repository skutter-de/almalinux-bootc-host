#!/bin/bash
set -ouex pipefail

cp -avf /ctx/system_files/. /

### Pakete
dnf -y install \
    cloud-init \
    cloud-utils-growpart \
    qemu-guest-agent \
    nfs-utils \
    cifs-utils \
    git \
    sudo \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin
dnf clean all

### Dienste
systemctl enable docker.service qemu-guest-agent.service growroot.service
for u in cloud-init-local cloud-init-main cloud-init-network cloud-config cloud-final; do
    if [ -e /usr/lib/systemd/system/$u.service ]; then systemctl enable $u.service; fi
done
systemctl enable bootc-upgrade-stage.timer

chmod 0755 /usr/libexec/growroot
chmod 0440 /etc/sudoers.d/wheel-nopasswd
visudo -cf /etc/sudoers.d/wheel-nopasswd
