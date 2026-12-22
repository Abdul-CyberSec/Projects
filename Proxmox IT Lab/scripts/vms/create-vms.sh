#!/bin/bash
# Creates the six lab VMs on a Proxmox VE host (run as root on the host).
# Storage "local" is a directory store, so disks are qcow2 (thin, snapshot-capable).
# Before running:
#   - ISOs in /var/lib/vz/template/iso: Windows Server 2022 eval, Windows 11, OPNsense DVD (unzipped)
#   - Cloud images in /var/lib/vz/template/cloud: Ubuntu 24.04 (noble) and Debian 12 genericcloud
#   - Cloud-init user-data from ../../cloud-init copied to /var/lib/vz/snippets/ ("snippets" content enabled on local)
#   - Bridge vmbr1 created (VLAN-aware, no physical port). vmbr0 is the home network.
set -e
ISO=local:iso
CL=/var/lib/vz/template/cloud
WIN_SERVER_ISO=WinServer2022_eval_en-us.iso
WIN11_ISO=Win11_24H2_English_x64.iso
OPNSENSE_ISO=OPNsense-26.7-dvd-amd64.iso

# 201 DC01 - Windows Server 2022 (Active Directory, DNS, file share). SATA disk + E1000 NIC: no extra drivers needed.
qm create 201 --name DC01 --memory 4096 --cores 2 --cpu host --ostype win11 --machine q35 \
  --sata0 local:50,format=qcow2 --ide2 $ISO/$WIN_SERVER_ISO,media=cdrom \
  --net0 e1000,bridge=vmbr1 --boot 'order=sata0;ide2'

# 202 PC01 - Windows 11 client (UEFI, Secure Boot keys, TPM 2.0 to meet Windows 11 requirements)
qm create 202 --name PC01 --memory 4096 --cores 2 --cpu host --ostype win11 --machine q35 --bios ovmf \
  --efidisk0 local:1,format=qcow2,efitype=4m,pre-enrolled-keys=1 --tpmstate0 local:1,version=v2.0 \
  --sata0 local:64,format=qcow2 --ide2 $ISO/$WIN11_ISO,media=cdrom \
  --net0 e1000,bridge=vmbr1 --boot 'order=sata0;ide2'

# 204 FW01 - OPNsense: net0 = WAN (home network), net1 = trunk to the lab (VLAN 10 and 20)
qm create 204 --name FW01 --memory 2048 --cores 2 --cpu host --ostype other --scsihw virtio-scsi-single \
  --scsi0 local:20,format=qcow2 --ide2 $ISO/$OPNSENSE_ISO,media=cdrom \
  --net0 virtio,bridge=vmbr0 --net1 virtio,bridge=vmbr1 --boot 'order=scsi0;ide2'

# Linux VMs from cloud images, configured by cloud-init on first boot
mk_cloud(){ # id name image memMB cores diskGB
  qm create $1 --name $2 --memory $4 --cores $5 --cpu host --ostype l26 --scsihw virtio-scsi-single --agent 1 \
    --serial0 socket --vga serial0 --ide2 local:cloudinit --boot order=scsi0 \
    --cicustom "user=local:snippets/$2-user.yaml"
  qm set $1 --scsi0 local:0,import-from=$CL/$3,format=qcow2 >/dev/null
  qm disk resize $1 scsi0 ${6}G
}

# 203 SCAN01 - Nessus. net0 home network (plugin updates), net1 lab
mk_cloud 203 SCAN01 noble-server-cloudimg-amd64.img 4096 2 40
qm set 203 --net0 virtio,bridge=vmbr0 --net1 virtio,bridge=vmbr1 --ipconfig0 ip=dhcp --ipconfig1 ip=10.10.10.20/24

# 205 MON01 - Uptime Kuma. net1 (home) is temporary until FW01 routes the lab
mk_cloud 205 MON01 debian-12-genericcloud-amd64.qcow2 1024 1 10
qm set 205 --net0 virtio,bridge=vmbr1 --net1 virtio,bridge=vmbr0 --ipconfig0 ip=10.10.10.40/24 --ipconfig1 ip=dhcp

# 206 SEC01 - Wazuh all-in-one (needs 8 GB). net1 (home) is temporary until FW01 routes the lab
mk_cloud 206 SEC01 noble-server-cloudimg-amd64.img 8192 2 50
qm set 206 --net0 virtio,bridge=vmbr1 --net1 virtio,bridge=vmbr0 --ipconfig0 ip=10.10.10.30/24 --ipconfig1 ip=dhcp

for id in 203 205 206; do qm start $id; done
qm list
