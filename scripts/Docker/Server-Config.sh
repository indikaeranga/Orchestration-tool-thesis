#!/bin/bash
# Docker Swarm setup script for CentOS Stream 9
# Hardware: 4.6 GB RAM, 50 GB disk, 4 cores (2 processors × 2 cores)

set -e

echo "[1/3] Updating system..."
sudo dnf update -y

echo "[2/3] Configuring system settings..."
# Enable IP forwarding
echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p

# Load required kernel modules
sudo modprobe overlay
sudo modprobe br_netfilter
cat <<EOF | sudo tee /etc/modules-load.d/docker-swarm.conf
overlay
br_netfilter
EOF

echo "[3/3] Configuring firewall rules..."
sudo firewall-cmd --permanent --add-port=2377/tcp    # Swarm manager
sudo firewall-cmd --permanent --add-port=7946/tcp    # Node communication
sudo firewall-cmd --permanent --add-port=7946/udp
sudo firewall-cmd --permanent --add-port=4789/udp    # Overlay network
sudo firewall-cmd --permanent --add-service=http     # Optional for apps
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload

echo "Server Configurations done. Follow the docker official document for create docker swarm."