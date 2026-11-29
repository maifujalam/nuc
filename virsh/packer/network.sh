#!/bin/bash
set -euxo pipefail

# --- 1. Classic NIC names via GRUB ---
sudo tee /etc/default/grub.d/99-net-ifnames.cfg > /dev/null <<'EOF'
GRUB_CMDLINE_LINUX="${GRUB_CMDLINE_LINUX} net.ifnames=0 biosdevname=0"
EOF

sudo update-grub

# --- 2. Stop cloud-init from rewriting netplan on first boot ---
sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg > /dev/null <<'EOF'
network: {config: disabled}
EOF

sudo rm -f /etc/netplan/50-cloud-init.yaml

# --- 3. Base netplan: only eth0 (Vagrant management NIC) uses DHCP ---
sudo tee /etc/netplan/00-installer-config.yaml > /dev/null <<'EOF'
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      dhcp4: true
      dhcp6: false
EOF

# --- 4. eth1: no DHCP, plus your lab routes (Vagrant adds the IP) ---
sudo tee /etc/netplan/99-vm-routing.yaml > /dev/null <<'EOF'
network:
  version: 2
  ethernets:
    eth1:
      dhcp4: false
      dhcp6: false
      routes:
        - to: 192.168.10.0/24
          via: 192.168.100.1
        - to: 192.168.1.0/24
          via: 192.168.100.1
        - to: 10.8.0.0/24
          via: 192.168.100.1
EOF

sudo chmod 600 /etc/netplan/*.yaml

# Do NOT run "netplan apply" here. The build VM still uses ens* names,
# so applying now would cut Packer's SSH connection.