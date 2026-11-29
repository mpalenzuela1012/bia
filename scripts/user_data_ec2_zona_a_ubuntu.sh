#!/bin/bash
set -euo pipefail
exec > >(tee -a /var/log/user-data-custom.log) 2>&1

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
USER_NAME=ubuntu
WORKDIR=$(mktemp -d)
cd "$WORKDIR"

# Update e pacotes básicos
apt-get update
apt-get upgrade -y
apt-get install -y git jq zip unzip ncdu mariadb-client curl wget htop ca-certificates

# AWS CLI v2 (detecta arquitetura)
ARCH=$(uname -m)   # x86_64 ou aarch64
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${ARCH}.zip" -o awscliv2.zip
unzip -q awscliv2.zip
./aws/install --update

# Docker + compose
curl -fsSL https://get.docker.com -o get-docker.sh
sh ./get-docker.sh
usermod -aG docker "$USER_NAME"
systemctl enable --now docker

# Swap de 4 GB
if ! swapon --show | grep -q /swapfile; then
  fallocate -l 4G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  grep -q '^/swapfile' /etc/fstab || echo "/swapfile swap swap defaults 0 0" >> /etc/fstab
fi

# Node 24 + npm
curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
apt-get install -y nodejs

# uv (e Python 3.11 gerenciado pelo uv, sem mexer no python3 do sistema)
sudo -iu "$USER_NAME" bash -c 'curl -LsSf https://astral.sh/uv/install.sh | sh'
echo 'export PATH="$HOME/.local/bin:$PATH"' >> /home/$USER_NAME/.bashrc
sudo -iu "$USER_NAME" bash -c '$HOME/.local/bin/uv python install 3.11'

# Limpeza
cd /
rm -rf "$WORKDIR"
echo "User data concluído"