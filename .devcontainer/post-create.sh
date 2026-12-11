#!/usr/bin/env bash
# Installe les outils du cours aux versions figées, à la création du codespace.
set -euo pipefail
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.9.0 bash
sudo apt-get update -qq
sudo apt-get install -y -qq podman uidmap
