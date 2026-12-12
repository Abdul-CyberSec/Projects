# Remote Access VPN on Proxmox (WireGuard or Tailscale)

This guide sets up a VPN inside a Proxmox LXC container so you can reach your home lab securely from anywhere. Choose one of two options:

| | WireGuard | Tailscale |
| --- | --- | --- |
| How it works | Self-hosted VPN server you manage | Managed mesh VPN built on WireGuard |
| Inbound port on your router | **Required**: forward the WireGuard UDP port to the container | **Not required** |
| Best for | Full control, no third-party account | Quick setup, works behind NAT |

## Prerequisites

- A running Proxmox VE server
- A Debian or Ubuntu LXC container for the VPN, with a **static** IP address

> **Security notes.** Read any script before you run it, and change default passwords immediately. The steps below that enable root SSH login are for convenience in a lab. For anything longer-lived, use SSH keys, or skip SSH and open a console from Proxmox (`pct enter <ID>`).

---

## Option A: WireGuard

### 1. Install WireGuard in the container

SSH into the Proxmox node and run the community helper script:

```bash
bash -c "$(wget -qLO - https://github.com/tteck/Proxmox/raw/main/ct/wireguard.sh)"
```

Script source: <https://tteck.github.io/Proxmox/>. This project has since moved, so check where it is maintained now and read the script before running it.

When the install finishes it prints the address the WireGuard web interface listens on, for example `192.168.x.x:10086`.

### 2. Sign in

Open that address in a browser to reach the sign-in page.

![WireGuard sign-in page](https://github.com/user-attachments/assets/47d2992c-74a2-45a7-8c40-d186ab0e9865)

The default credentials are `admin` / `admin`. **Change them straight away.** You will be prompted to create an account.

### 3. Create the tunnel

On the home page open **Configuration** and create the WireGuard tunnel. Set the listen port (I used `1194`) and the tunnel address (`10.0.0.1/24`).

![WireGuard configuration](https://github.com/user-attachments/assets/11ad6b59-51df-4c76-9cf6-ff0ee1a85bcd)

### 4. Create a client

Click the button to add a client. The default settings are fine.

![Add client button](https://github.com/user-attachments/assets/7f569cb8-fa26-44f7-bdfc-c3a7220888fa)

Import the client configuration into the WireGuard app on your device. For access from outside your home network, forward the listen port (UDP) on your router to the container's IP address. The VPN is then ready.

---

## Option B: Tailscale

### 1. Install Tailscale in the container

Inside the container, install Tailscale with the official script. Review it first at <https://tailscale.com/download/linux>:

```bash
curl -fsSL https://tailscale.com/install.sh | sh
```

**Optional: enable root SSH login for this lab.** Log in to the container as `root` with the password you set, then edit the SSH configuration:

```bash
nano /etc/ssh/sshd_config
```

Find `PermitRootLogin`, remove the leading `#` and set it to `yes`. Save with Ctrl+O, exit with Ctrl+X, and restart SSH. Switch to key-based login and disable this afterwards.

![Editing PermitRootLogin](https://github.com/user-attachments/assets/fc8a4ccb-9389-4530-ad1c-167e0d1227e1)

### 2. Enable IP forwarding

To advertise subnets, enable IPv4 and IPv6 forwarding:

```bash
nano /etc/sysctl.conf
```

Uncomment the forwarding lines shown below, save, then **shut down the container**.

![sysctl forwarding settings](https://github.com/user-attachments/assets/1df0995f-1e4b-423d-b808-86fc269048ee)

### 3. Give the container access to the TUN device

On the Proxmox node, edit the container's config. `103` is my container's ID; yours will differ.

```bash
nano /etc/pve/lxc/103.conf
```

Add these two lines below the `unprivileged` line:

```
lxc.cgroup2.devices.allow: c 10:200 rwm
lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file
```

Source: [Tailscale in an unprivileged LXC container](https://tailscale.com/kb/1130/lxc-unprivileged).

![LXC configuration](https://github.com/user-attachments/assets/ff7c3e5a-7e0e-446a-b575-0221a6152b64)

### 4. Start Tailscale

Start the container and run the command below. Replace the example subnet with your own LAN range in CIDR notation:

```bash
tailscale up --advertise-routes=192.168.1.0/24 --advertise-exit-node
```

References: [subnet routers](https://tailscale.com/kb/1019/subnets) and [exit nodes](https://tailscale.com/kb/1408/quick-guide-exit-nodes).

Tailscale prints a URL. Open it and sign in to connect the machine.

### 5. Approve the routes in the admin console

In the Tailscale admin console, open the three-dot menu for the new machine and:

1. Choose **Disable key expiry**, so the connection does not lapse.
2. Choose **Edit route settings** and enable both the **subnet route** and the **exit node**.

![Route settings](https://github.com/user-attachments/assets/8c80bc8c-a785-47a7-b9d0-f2e5ce6ae351)

---

## Result

You can now reach your Proxmox web interface and the rest of your lab securely from anywhere, through either WireGuard or Tailscale.

## Hardening checklist

- Change all default passwords.
- Use SSH keys, and turn off root password login.
- Keep Proxmox, the container and the VPN software updated.
- Expose only the ports you need (WireGuard's UDP port, if you chose that option).
