#!/bin/bash
# Kubernetes Node Setup Script for CentOS Stream 9
# Hardware: 4.6 GB RAM, 50 GB disk, 4 cores (2 processors × 2 cores)

set -e

echo "[1/4] Updating system..."
sudo dnf update -y

echo "[2/4] Disabling swap (required for Kubernetes)..."
sudo swapoff -a
sudo sed -i '/swap/d' /etc/fstab

echo "[3/4] Configuring kernel modules and sysctl..."
# Load modules
sudo modprobe overlay
sudo modprobe br_netfilter
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

# Apply sysctl params
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sudo sysctl --system

echo "[4/4] Configuring firewall rules..."
# Control-plane node ports
sudo firewall-cmd --permanent --add-port=6443/tcp   # Kubernetes API server
sudo firewall-cmd --permanent --add-port=2379-2380/tcp # etcd server (only if control-plane)
sudo firewall-cmd --permanent --add-port=10250/tcp  # kubelet API
sudo firewall-cmd --permanent --add-port=10259/tcp  # kube-scheduler
sudo firewall-cmd --permanent --add-port=10257/tcp  # kube-controller-manager

# Worker node ports
sudo firewall-cmd --permanent --add-port=30000-32767/tcp # NodePort services
sudo firewall-cmd --reload

echo "Server Configurations done. Follow the kubernetes official document for create cluster!"

