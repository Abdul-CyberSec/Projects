# Proxmox IT Lab: a Small Company Network at Home

This project builds a small organisation's IT environment on a single Proxmox VE server: a Windows Server domain, a staff PC, a firewall that splits servers from users, a vulnerability scanner, uptime monitoring and a SIEM. I built it to practise the day-to-day work of an IT support and systems administration team (user accounts, Group Policy, troubleshooting, patching, monitoring and security alerts) on machines I can break and rebuild.

Everything that can be automated is: the Linux servers configure themselves on first boot with cloud-init, and the Windows installs run from answer files. The whole lab can be rebuilt from this folder in about an hour.

| | |
| --- | --- |
| Hypervisor | Proxmox VE 9.3 on a mini PC (20 threads, 32 GB RAM, 512 GB NVMe, 2 × Intel I226-V) |
| Virtual machines | 6: Windows Server 2022, Windows 11, OPNsense, Debian 12, 2 × Ubuntu 24.04 |
| Domain | `lab.local` |
| Networks | VLAN 10 servers `10.10.10.0/24`, VLAN 20 users `10.10.20.0/24` |
| Tools | Active Directory, Group Policy, OPNsense, Nessus Essentials, Uptime Kuma, Wazuh |

---

## Network design

```mermaid
flowchart LR
  Internet((Internet)) --- Home[Home router]
  Home --- WAN
  subgraph Proxmox host
    WAN[vmbr0: home network] --- FW01[FW01 OPNsense]
    FW01 --- LAB[vmbr1: VLAN-aware lab bridge]
    LAB --- V10
    LAB --- V20
    subgraph V10[VLAN 10: servers 10.10.10.0/24]
      DC01[DC01 Windows Server 2022<br/>AD, DNS, file share<br/>10.10.10.10]
      SCAN01[SCAN01 Nessus<br/>10.10.10.20]
      SEC01[SEC01 Wazuh<br/>10.10.10.30]
      MON01[MON01 Uptime Kuma<br/>10.10.10.40]
    end
    subgraph V20[VLAN 20: users 10.10.20.0/24]
      PC01[PC01 Windows 11<br/>DHCP]
    end
  end
```

The lab sits on its own bridge (`vmbr1`) with **no physical port**, so nothing in it can reach the home network directly. All traffic in and out goes through the OPNsense firewall, the same way a company's internal network sits behind its edge firewall. Every server uses gateway `10.10.10.1` and DNS `10.10.10.10` (the domain controller).

| ID | VM | System | Resources | Role |
| --- | --- | --- | --- | --- |
| 201 | DC01 | Windows Server 2022 | 2 vCPU, 4 GB, 50 GB | Domain controller: users, groups, OUs, Group Policy, DNS, Finance file share |
| 202 | PC01 | Windows 11 Pro | 2 vCPU, 4 GB, 64 GB, UEFI + TPM 2.0 | Domain-joined staff PC for reproducing and fixing user problems |
| 203 | SCAN01 | Ubuntu 24.04 + Nessus Essentials | 2 vCPU, 4 GB, 40 GB | Vulnerability scanning |
| 204 | FW01 | OPNsense | 2 vCPU, 2 GB, 20 GB | Firewall and router between the VLANs, DHCP, NAT |
| 205 | MON01 | Debian 12 + Uptime Kuma | 1 vCPU, 1 GB, 10 GB | Uptime checks and alerts |
| 206 | SEC01 | Ubuntu 24.04 + Wazuh | 2 vCPU, 8 GB, 50 GB | SIEM: Windows log collection and security alerts |

## Prerequisites

- A Proxmox VE server with about 25 GB of free RAM and 150 GB of free disk
- ISOs: Windows Server 2022 evaluation, Windows 11, OPNsense DVD image
- Cloud images: Ubuntu 24.04 (`noble-server-cloudimg-amd64.img`) and Debian 12 (`debian-12-genericcloud-amd64.qcow2`)
- An SSH key pair on your own computer, for key-only logins to the Linux VMs

> **Security notes.** Read every script before running it. Nothing in this folder contains a password or private key: replace the placeholder public key in the cloud-init files with your own. Keep the lab bridge without a physical port so the lab stays isolated, and change every default or generated password straight away.

---

## Step 1: Prepare the Proxmox host

Script: [`scripts/host/host-setup.sh`](scripts/host/host-setup.sh)

1. **Repositories.** A Proxmox install without a subscription has the paid enterprise repository enabled, so `apt update` fails. I disabled it and used the free no-subscription repository, then upgraded the host (Proxmox 9.2 to 9.3 and a new kernel) before building anything, so an update wouldn't land in the middle of a lab session.
2. **Automatic security updates.** `unattended-upgrades` installs Debian security fixes every day. Proxmox's own packages are left for manual upgrades, because Proxmox advises against unattended upgrades of the hypervisor.
3. **Lab bridge.** I created `vmbr1`, VLAN-aware, with no bridge ports. VLAN-aware means one bridge can carry VLAN 10 and VLAN 20 to the firewall as a trunk, like a managed switch.
4. **Storage.** My storage is a directory store (`local`), not LVM-thin. So every disk is **qcow2**, which keeps disks thin (they only use the space written) and still supports snapshots. I also enabled the `snippets` content type, which cloud-init needs.

## Step 2: Fix a network card that kept dropping off

While setting up, the server disappeared from the network twice: no ping, no web interface, no SSH, and the link light on the network port went out. It only came back after a reboot.

The kernel log showed the cause:

```
igc 0000:02:00.0 enp2s0: NIC Link is Down
vmbr0: port 1(enp2s0) entered disabled state
```

There was no driver error before it, and the link never came back by itself. The card is an **Intel I226-V**, which is known for dropping its link when PCIe power saving puts it to sleep. I fixed it in two layers:

1. **Root cause:** added `pcie_aspm=off pcie_port_pm=off` to the kernel command line in GRUB, so the card is never put into a low-power state.
2. **Safety net:** a systemd timer ([`nic-watchdog.sh`](scripts/host/nic-watchdog.sh)) checks the link every minute. If it has been down for 20 seconds, it bounces the interface; if that fails, it reloads the `igc` driver. Each action is written to the system log under `nic-watchdog`.

After a reboot I confirmed the new kernel command line was active and the watchdog timer was running.

## Step 3: Create the virtual machines

Script: [`scripts/vms/create-vms.sh`](scripts/vms/create-vms.sh)

All six VMs are created with `qm` in one script. Some choices worth explaining:

- **Windows VMs use SATA disks and Intel E1000 network cards.** These are slower than VirtIO, but Windows has the drivers built in, so the install needs no driver disk.
- **PC01 has UEFI, pre-enrolled Secure Boot keys and a virtual TPM 2.0**, because Windows 11 refuses to install without them.
- **FW01 has two network cards:** `net0` on the home network as its WAN, and `net1` on the lab bridge as a trunk for VLAN 10 and 20.
- **IDs 201 to 206**, because 101 to 106 were already used by my VPN, Tailscale and Kali machines.

## Step 4: Build the Linux servers with cloud-init

Files: [`cloud-init/`](cloud-init)

Instead of running three installers, I imported Ubuntu and Debian **cloud images** as the VMs' disks and attached a cloud-init configuration. On first boot each VM:

- sets its hostname and a static lab address;
- creates a user `abdul` who can only log in with my SSH key (no password login);
- installs the QEMU guest agent, so Proxmox can see its IP addresses and shut it down cleanly;
- installs its own software:
  - **MON01:** Docker, then Uptime Kuma in a container on port 3001;
  - **SEC01:** the Wazuh all-in-one installer (indexer, server and dashboard). The script finds the newest Wazuh 4.x release itself;
  - **SCAN01:** a clean Ubuntu ready for Nessus.

All three were installed and answering within about ten minutes, with no manual steps.

Until the firewall is built, the lab has no internet of its own. MON01 and SEC01 therefore have a **temporary** second network card on the home network so they can download their software. It is removed once FW01 is routing the lab.

## Step 5: Install Windows from answer files

Files: [`windows/`](windows)

Each Windows VM gets a second virtual CD containing an `autounattend.xml`. Windows Setup finds it automatically and:

- wipes and partitions the disk (MBR for DC01 on BIOS, GPT with EFI and MSR partitions for PC01 on UEFI);
- picks the edition by index: Server 2022 Standard (Desktop Experience) and Windows 11 Pro. I listed the editions in each ISO with `wiminfo` to find the right index;
- sets the computer name, UK keyboard, UK regional settings and UK time zone;
- on PC01, sets the `BypassNRO` registry value so a local account can be created without internet.

I deliberately left two things out of the answer files: **accepting the licence terms** and **setting passwords**. Setup stops at those screens so a person does them, and no password is ever stored in a file.

## Step 6: Nessus Essentials

On SCAN01 I installed the latest Nessus `.deb` from Tenable, enabled the `nessusd` service and confirmed it was listening on port 8834. Activation is done in the Nessus web interface with the free Essentials code from Tenable.

## Step 7: Snapshots

Once each Linux VM finished setting up, I took a `clean-install` snapshot. If a lab exercise breaks a machine, rolling back takes seconds: **VM > Snapshots > clean-install > Rollback**.

---

## Problems I hit

| Problem | Cause | Fix |
| --- | --- | --- |
| Server kept disappearing from the network | Intel I226-V link dropping under PCIe power saving | Kernel parameters plus a link watchdog (Step 2) |
| `apt update` errors on the host | Enterprise repository enabled without a subscription | Disabled it, used the no-subscription repository |
| Lab VMs can't download software | The isolated bridge has no route out until the firewall exists | Temporary second NIC on the home network, removed later |
| Windows 11 install blocked at the network screen | Windows 11 wants an internet connection for a Microsoft account | `BypassNRO` set by the answer file, then a local account |
| Commands mangled when run over SSH from Windows | PowerShell rewrites quotes in arguments to native programs | Sent each script over SSH as a file (`ssh host 'bash -s' < script.sh`) |

## Next: lab exercises

The environment is now ready for these exercises, which I'll write up here as I complete them:

1. **Active Directory:** create the `lab.local` forest, OUs, users and groups; join PC01 to the domain.
2. **Group Policy and permissions:** a Finance share with share and NTFS permissions, a password and lockout policy, a drive mapped by GPO; lock an account out and trace it with event ID 4740.
3. **Troubleshooting:** break and fix DNS, DHCP and addressing; diagnose a slow PC; fix a stuck print spooler.
4. **Vulnerability management:** credentialed and uncredentialed Nessus scans, prioritising findings, fixing one and rescanning to prove it.
5. **Firewall and VLANs:** move servers and users onto VLAN 10 and 20 behind OPNsense, with DHCP, NAT and ordered firewall rules.
6. **Backups and monitoring:** `vzdump` backups with a test restore, and Uptime Kuma checks for every service.
7. **Endpoint security:** Wazuh agents on DC01 and PC01, BitLocker with recovery keys stored in AD, and Defender settings by Group Policy.
