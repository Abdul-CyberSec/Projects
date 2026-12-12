# Honeypot Lab: Cowrie, Zeek and Suricata

A honeypot is a decoy system built to attract attackers and divert them from real targets, so their methods can be studied and threat intelligence gathered.

> **Status:** setup is complete. The attack and analysis section is still being written.

## Scope

This project deploys and monitors an internal honeypot environment on an isolated network, using three tools:

- **Cowrie** is a medium-interaction SSH/Telnet honeypot. It emulates a vulnerable system and records attacker commands, malware downloads and brute-force attempts.
- **Zeek** is a network analysis framework. It logs and interprets traffic patterns, giving insight into attacker behaviour and lateral movement.
- **Suricata** is an intrusion detection and prevention engine. It raises alerts on malicious signatures and abnormal traffic.

I chose these three to capture both the *how* (the commands and techniques Cowrie records) and the *why* (the network-level context from Zeek and Suricata). Combining them gives a fuller picture of adversary tactics inside a controlled network.

## Learning objectives

- Understand the purpose and role of honeypots in cybersecurity.
- Deploy and configure a honeypot in a controlled environment.
- Monitor and analyse the malicious activity it captures.
- Document findings to improve threat detection and response.

## Architecture

Everything runs on Proxmox VE and communicates over an internal bridge (`vmbrHP`) that has no IP address and no physical ports, which keeps lab traffic away from my home network.

| VM | ID | Role | Resources |
| --- | --- | --- | --- |
| `HPcowrie` | 108 | Runs the Cowrie honeypot | 2 GB RAM, 2 cores, 20–40 GB disk |
| `analysis` | 109 | Runs Zeek and Suricata | 4–8 GB RAM, 2–4 cores, 40–80 GB disk |
| `attacker` | 110 | Generates attack traffic | 4–8 GB RAM, 2–4 cores, 30–60 GB disk |

All three VMs attach to `vmbrHP`.

## Steps

### 1. Prepare Proxmox

1. Upload the Ubuntu Server ISO to Proxmox storage.
2. Create an internal Linux bridge named `vmbrHP` with no IP address and no physical ports.

   <img width="1336" height="89" alt="Creating the vmbrHP bridge" src="https://github.com/user-attachments/assets/60f73356-451a-4fde-9962-7b128ceefa9e" />

3. Create the three VMs from the table above, with their network set to `vmbrHP`.

   <img width="255" height="71" alt="The three VMs" src="https://github.com/user-attachments/assets/efc3d6cb-976e-4920-9b0a-1e5695dea5a7" />

### 2. Assign static IP addresses

Useful documentation: [Ubuntu network configuration](https://documentation.ubuntu.com/server/explanation/networking/configuring-networks/) and [Netplan YAML reference](https://netplan.readthedocs.io/en/latest/netplan-yaml/).

First find each VM's interface name. In this lab all three VMs share the same name.

```bash
ip -br a
```

<img width="256" height="30" alt="Interface name" src="https://github.com/user-attachments/assets/edbf72c7-a6e6-42dc-a814-4508d870bf18" />

Then open the Netplan configuration:

<img width="858" height="26" alt="Opening the Netplan file" src="https://github.com/user-attachments/assets/4519cbc0-3671-4d18-96c5-56a604f15d2a" />

**HPcowrie**

<img width="924" height="252" alt="HPcowrie Netplan configuration" src="https://github.com/user-attachments/assets/4bbece17-281d-409e-9b3a-d2dac4a88f07" />
<img width="743" height="213" alt="HPcowrie applying configuration" src="https://github.com/user-attachments/assets/d6530ad8-c1f6-4cfa-8a75-55269cde6666" />

**analysis**

<img width="723" height="224" alt="analysis Netplan configuration" src="https://github.com/user-attachments/assets/3300e580-0970-46d8-9978-40af86410b73" />
<img width="1202" height="167" alt="analysis configuration, continued" src="https://github.com/user-attachments/assets/f30106a4-60cd-4ec0-8ec5-7f511123d6f3" />
<img width="1146" height="96" alt="analysis applying configuration" src="https://github.com/user-attachments/assets/28955e1b-1914-4f85-8189-7885e647f7a2" />

**attacker**

<img width="399" height="223" alt="attacker Netplan configuration" src="https://github.com/user-attachments/assets/64f0eb2f-3a1e-436d-bc22-854974db3d8b" />
<img width="779" height="180" alt="attacker applying configuration" src="https://github.com/user-attachments/assets/6d963193-0b35-4eba-9117-d99d32aac83e" />

**Verify connectivity** by pinging between the VMs:

<img width="699" height="139" alt="Ping test, part 1" src="https://github.com/user-attachments/assets/f9a4e562-44a8-4409-b07d-8a3147ab00ca" />
<img width="743" height="246" alt="Ping test, part 2" src="https://github.com/user-attachments/assets/cd168b46-74f2-4425-af5a-20ebe2bef671" />

### 3. Install Cowrie (on `HPcowrie`)

Cowrie runs in Docker, so install Docker Engine and Docker Compose first, following the [official Ubuntu instructions](https://docs.docker.com/engine/install/ubuntu). Confirm Docker is running.

<img width="774" height="649" alt="Docker running" src="https://github.com/user-attachments/assets/fcbbd71e-6405-44f7-9657-ff4557fcd4ea" />

Clone the [official Cowrie repository](https://github.com/cowrie/cowrie), which includes Docker support and documentation, and move into its `docker` directory.

<img width="753" height="308" alt="Cloning Cowrie" src="https://github.com/user-attachments/assets/67eebe5c-1a5d-4dbf-87a5-a1ce41453991" />
<img width="499" height="114" alt="Docker directory" src="https://github.com/user-attachments/assets/36984e4f-4522-4af2-aad1-9108088a239c" />

Start Cowrie and confirm it is listening on port 2222:

```bash
docker run -p 2222:2222 cowrie/cowrie:latest
```

<img width="740" height="156" alt="Cowrie started" src="https://github.com/user-attachments/assets/e722071f-8f97-47ba-bc04-b392d3dd05f1" />

### 4. Install Zeek and Suricata (on `analysis`)

**Zeek**

1. Add the Zeek repository for Ubuntu 24.04:

   ```bash
   echo 'deb http://download.opensuse.org/repositories/security:/zeek/xUbuntu_24.04/ /' | sudo tee /etc/apt/sources.list.d/security:zeek.list
   ```

   <img width="1205" height="71" alt="Adding the Zeek repository" src="https://github.com/user-attachments/assets/f04d4600-80e8-4a80-b88d-52c31ad83d22" />

2. Add the repository's GPG key:

   <img width="814" height="110" alt="Adding the GPG key" src="https://github.com/user-attachments/assets/a0616aa3-0b2e-4856-bdc7-68454719f56b" />

3. Install Zeek:

   <img width="737" height="29" alt="Installing Zeek" src="https://github.com/user-attachments/assets/5b06dc13-db0d-4a68-908d-0a8e17760fc3" />

   When prompted, use Tab to select **OK** and accept the default configuration.

   <img width="774" height="487" alt="Zeek installer prompt" src="https://github.com/user-attachments/assets/56952d43-2835-41aa-9f52-a628f28c6409" />

4. Add Zeek to your path so you can run its command-line tools:

   <img width="784" height="80" alt="Adding Zeek to the path" src="https://github.com/user-attachments/assets/caf3e8d9-a016-4b29-b6f3-3cd578161adc" />

5. Check the version and available commands:

   <img width="708" height="50" alt="Checking the Zeek version" src="https://github.com/user-attachments/assets/28f5c4d4-746e-4e8c-baa2-ccd967e770e8" />

6. Edit the Zeek node configuration and make sure it uses your interface:

   <img width="730" height="28" alt="Opening the node configuration" src="https://github.com/user-attachments/assets/e9369090-0ac8-414a-b875-a7df92dfe9aa" />
   <img width="1127" height="597" alt="Interface set in the node configuration" src="https://github.com/user-attachments/assets/e89cde68-95c7-4b13-978b-f76070b2f6b6" />

7. Deploy Zeek and check that it is running:

   <img width="703" height="33" alt="Deploying Zeek" src="https://github.com/user-attachments/assets/e66415d4-606d-4fd5-9e1b-a02304a9f108" />
   <img width="579" height="51" alt="Zeek status" src="https://github.com/user-attachments/assets/4f30cfc9-a70e-461d-a991-2c04eece0b14" />

**Suricata**

1. Install Suricata:

   <img width="1169" height="75" alt="Installing Suricata" src="https://github.com/user-attachments/assets/de123086-cebd-458a-a9f7-c9b7275792f4" />

2. Open `/etc/default/suricata` with `sudo nano` and set `IFACE` to your interface:

   <img width="1178" height="575" alt="Setting IFACE" src="https://github.com/user-attachments/assets/0222e40b-5580-4f72-b598-645c99e13f70" />

3. Confirm Suricata is running:

   <img width="1198" height="276" alt="Suricata status" src="https://github.com/user-attachments/assets/e3c68ba6-f2f7-4179-9bdb-136b78c2cb1d" />

### 5. Run the attacks (on `attacker`)

From the attacker VM, run the first test command against the honeypot:

<img width="885" height="29" alt="First attack command" src="https://github.com/user-attachments/assets/8e9d5983-b129-4801-84dd-2de3ff630b31" />

*The remaining attack scenarios and the analysis of what Cowrie, Zeek and Suricata captured are still to come.*

## Safety

- Keep `vmbrHP` isolated. A honeypot is deliberately attractive to attackers and should never be able to reach other networks.
- Installing Docker, Zeek and Suricata needs package downloads, so the VMs need internet access at that stage. Remove it before running the attacks.
- Run only commands and tools you are authorised to use, on systems you own.
