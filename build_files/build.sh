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

### Schutz vor v3-Binaries: der Builder hat dieselbe alte CPU wie pve1/nuc, daher scheitert der Build hier, wenn ein Paket v3 braucht
/usr/bin/dockerd --version
/usr/bin/containerd --version
/usr/bin/docker --version

### Dienste
systemctl enable docker.service qemu-guest-agent.service growroot.service
for u in cloud-init-local cloud-init-main cloud-init-network cloud-config cloud-final; do
    if [ -e /usr/lib/systemd/system/$u.service ]; then systemctl enable $u.service; fi
done
systemctl enable bootc-upgrade-stage.timer

chmod 0755 /usr/libexec/growroot
chmod 0440 /etc/sudoers.d/wheel-nopasswd
visudo -cf /etc/sudoers.d/wheel-nopasswd

### Signaturpruefung: Updates dieses Images nur annehmen, wenn mit dem Key aus cosign.pub signiert (siehe .github/workflows/build.yml)
python3 - <<'PY'
import json
import os
p = "/etc/containers/policy.json"
# Standard-Policy liegt in /usr/share/containers; /etc/containers/policy.json uebersteuert sie
pol = json.load(open(p if os.path.exists(p) else "/usr/share/containers/policy.json"))
pol.setdefault("transports", {}).setdefault("docker", {})["ghcr.io/skutter-de/almalinux-bootc-host"] = [
    {"type": "sigstoreSigned", "keyPath": "/etc/pki/containers/skutter-de.pub",
     "signedIdentity": {"type": "matchRepository"}}]
json.dump(pol, open(p, "w"), indent=2)
PY
