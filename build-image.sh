#!/bin/bash
# Baut localhost/almalinux-bootc-host:latest auf Basis der x86-64-v2-Variante von almalinux-bootc.
set -euo pipefail
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run}
TAG=${ALMA_TAG:-10}
REPO=quay.io/almalinuxorg/almalinux-bootc
IMAGE=${IMAGE:-localhost/almalinux-bootc-host}

# Digest des Eintrags amd64/v2 aus der Manifestliste (podman --platform waehlt sonst die v3-Variante)
DIGEST=$(podman manifest inspect "${REPO}:${TAG}" | python3 -c '
import sys, json
for m in json.load(sys.stdin)["manifests"]:
    p = m["platform"]
    if p.get("architecture") == "amd64" and p.get("variant") == "v2":
        print(m["digest"]); break
else:
    sys.exit("kein amd64/v2-Eintrag im Manifest gefunden")')
echo "Basis: ${REPO}@${DIGEST} (Tag ${TAG}, amd64/v2)"
podman build --pull=newer --build-arg "BASE=${REPO}@${DIGEST}" -t "${IMAGE}:latest" .
