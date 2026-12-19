# almalinux-bootc-host

bootc-Image für Docker-Hosts (VMs auf Proxmox), Basis `quay.io/almalinuxorg/almalinux-bootc:10` in der **x86-64-v2**-Variante (läuft auch auf älteren Xeons/Celerons ohne AVX2).

- Provisionierung ausschließlich per **cloud-init** (Proxmox-Cloud-Init-Laufwerk, `--ciuser/--sshkeys/--ipconfig0`), kein Ignition.
- Docker CE aus dem **EL9**-Repo (die EL10-Builds von dockerd/containerd brauchen x86-64-v3).
- `growroot.service` erweitert Partition und XFS (`/var`) beim Boot nach `qm resize`.
- Updates: `bootc-upgrade-stage.timer` (stagt wöchentlich, Reboot bleibt manuell).

Image: `ghcr.io/skutter-de/almalinux-bootc-host:latest` (wöchentlicher Build, Sonntag).
Disk-Image: `./build-qcow2.sh` (bootc-image-builder, CentOS-Stream-9-basierte Version nötig auf v2-Hardware).
