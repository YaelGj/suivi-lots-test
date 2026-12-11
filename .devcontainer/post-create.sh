#!/usr/bin/env bash
# Installe les outils du cours aux versions figées, à la création du codespace.
set -euo pipefail
telecharger() { curl -fsSL --retry 5 --retry-all-errors "$@"; }
telecharger -o /tmp/kubectl https://dl.k8s.io/release/v1.35.5/bin/linux/amd64/kubectl
sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
telecharger https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.9.0 bash
sudo apt-get update -qq
sudo apt-get install -y -qq podman uidmap
