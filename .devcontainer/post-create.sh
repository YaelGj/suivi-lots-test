#!/usr/bin/env bash
# Installe les outils du cours aux versions figées, à la création du codespace.
set -euo pipefail
telecharger() { curl -fsSL --retry 5 --retry-all-errors "$@"; }
# kubectl par le dépôt apt officiel de Kubernetes, branche 1.35 (dl.k8s.io est injoignable depuis Codespaces, 11/12/2026).
sudo mkdir -p -m 755 /etc/apt/keyrings
telecharger https://pkgs.k8s.io/core:/stable:/v1.35/deb/Release.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.35/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null
sudo apt-get update -qq
sudo apt-get install -y -qq kubectl podman uidmap
telecharger https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.9.0 bash
