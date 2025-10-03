#!/bin/bash
# Base system configuration for HashiCorp Nomad + Consul servers
# CentOS Stream 9 | Specs: 4.6 GB RAM, 50 GB Disk, 4 Cores

set -e

echo "[1/4] Updating system..."
sudo dnf update -y
sudo dnf install -y unzip wget curl firewalld

echo "[2/4] Configuring system settings..."
# Enable IP forwarding & bridge traffic for containers
sudo modprobe overlay
sudo modprobe br_netfilter
cat <<EOF | sudo tee /etc/modules-load.d/nomad.conf
overlay
br_netfilter
EOF

cat <<EOF | sudo tee /etc/sysctl.d/99-nomad.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sudo sysctl --system

echo "[3/4] Creating Nomad/Consul users and directories..."
sudo useradd --system --home /etc/nomad.d --shell /bin/false nomad || true
sudo useradd --system --home /etc/consul.d --shell /bin/false consul || true

sudo mkdir -p /etc/nomad.d /opt/nomad /etc/consul.d /opt/consul
sudo chown -R nomad:nomad /etc/nomad.d /opt/nomad
sudo chown -R consul:consul /etc/consul.d /opt/consul
sudo chmod 750 /etc/nomad.d /etc/consul.d

echo "[4/4] Opening firewall ports for Nomad + Consul..."

# Nomad
sudo firewall-cmd --permanent --add-port=4646/tcp   # HTTP API/UI
sudo firewall-cmd --permanent --add-port=4647/tcp   # RPC
sudo firewall-cmd --permanent --add-port=4648/tcp   # Serf TCP
sudo firewall-cmd --permanent --add-port=4648/udp   # Serf UDP

# Consul
sudo firewall-cmd --permanent --add-port=8500/tcp   # HTTP API/UI
sudo firewall-cmd --permanent --add-port=8300/tcp   # Server RPC
sudo firewall-cmd --permanent --add-port=8301/tcp   # LAN gossip
sudo firewall-cmd --permanent --add-port=8301/udp
sudo firewall-cmd --permanent --add-port=8302/tcp   # WAN gossip (multi-dc)
sudo firewall-cmd --permanent --add-port=8302/udp
sudo firewall-cmd --permanent --add-port=8600/tcp   # DNS
sudo firewall-cmd --permanent --add-port=8600/udp
sudo firewall-cmd --reload

echo
echo "Base server configuration for Nomad is complete follow the official nomad documentation for create cluster"
