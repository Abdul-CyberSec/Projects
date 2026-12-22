#!/bin/bash
# One-off Proxmox host preparation (run as root on the host).
set -e

# 1. Use the free no-subscription repository instead of the paid enterprise one
sed -i '/^Enabled:/d' /etc/apt/sources.list.d/pve-enterprise.sources
echo "Enabled: no" >> /etc/apt/sources.list.d/pve-enterprise.sources
apt-get update && apt-get -y dist-upgrade

# 2. Automatic Debian security updates only (Proxmox packages are upgraded by hand)
apt-get -y install unattended-upgrades apt-listchanges
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

# 3. Lab bridge: VLAN-aware, no physical port, so the lab is isolated from the home network
pvesh create /nodes/$(hostname)/network --iface vmbr1 --type bridge --bridge_vlan_aware 1 --autostart 1
pvesh set /nodes/$(hostname)/network

# 4. Allow cloud-init snippets, backups and ISOs on the "local" directory store
pvesm set local --content rootdir,images,backup,iso,vztmpl,snippets

# 5. Intel I226-V fix: stop PCIe power saving from putting the NIC to sleep (takes effect after reboot)
sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 pcie_aspm=off pcie_port_pm=off"/' /etc/default/grub
update-grub

# 6. NIC watchdog: brings the link back if it still drops (files in this folder)
install -m 755 nic-watchdog.sh /usr/local/sbin/nic-watchdog.sh
cp nic-watchdog.service nic-watchdog.timer /etc/systemd/system/
systemctl daemon-reload && systemctl enable --now nic-watchdog.timer
