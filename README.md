# Abdul-CyberSec Projects

A collection of hands-on cybersecurity projects. Each one is a lab I built and documented step by step, so it can be repeated and checked by someone else. The repository shows how my skills develop as I move into a career in security.

Feedback, corrections and suggestions for improvement are welcome. Open an issue or a pull request.

## Projects

| Project | What it covers |
| --- | --- |
| [Honeypot](Honeypot) | A Cowrie SSH honeypot monitored with Zeek and Suricata on an isolated Proxmox network |
| [Apache Web Server Log Analysis](Apache%20Web%20Server%20Log%20Analysis) | Generating sample logs and finding brute-force, SQL injection and scanning activity with shell commands |
| [Wireshark](Wireshark%20) | Capturing traffic, applying display filters and inspecting packets |
| [Vulnerability Management 101](Vulnerability%20Management%20101%20) | Scanning a Windows VM with Nessus Essentials, with and without credentials, and remediating the findings |
| [Remote Access VPN Setup](Remote%20Access%20VPN%20Setup) | WireGuard or Tailscale in an LXC container on Proxmox, for remote access without exposing ports |
| [Proxmox IT Lab](Proxmox%20IT%20Lab) | A small company network on one Proxmox server: Windows Server domain, Windows 11 client, OPNsense with VLANs, Nessus, Uptime Kuma and Wazuh, built with scripts, cloud-init and unattended Windows installs |
| [Real World Networking: Small Office LAN](Real%20World%20Networking%3A%20Setting%20Up%20a%20Small%20Office%20LAN) | Cabling and addressing a small office network |
| [Conducting a Security Audit](Conducting%20a%20Security%20Audit%20) | An internal audit of a fictional company against NIST CSF: controls, compliance and risk |
| [Cyber Intelligence OS](Cyber%20Intelligence%20OS%20-%20Automated%20Threat%20Intelligence%20Newsletter) | Automated threat intelligence newsletter |
| [Blogs](Blogs) | Short written pieces on cybersecurity topics |

## A note on safety

These labs involve attack traffic, vulnerable software and relaxed security settings. Run them only on virtual machines and networks you own, and keep them isolated from your home or work network. Each project says which settings to undo afterwards.
