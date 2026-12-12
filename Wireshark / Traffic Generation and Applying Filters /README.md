# Wireshark: Traffic Generation and Display Filters

Wireshark is an open-source network protocol analyser. It captures network traffic so you can inspect it and spot suspicious or malicious activity.

## Learning objectives

- Understand what Wireshark is used for and when packet capture helps.
- Start, stop and save a capture.
- Tell capture filters and display filters apart.
- Apply basic display filters to isolate traffic by IP address, protocol or port.
- Generate traffic on purpose (ping, web browsing, simple client/server activity) and observe it.
- Inspect packet structure (Ethernet, IP, TCP/UDP headers) and interpret the key fields.
- Save, export and document captures for analysis or reporting.

## Walkthrough

Environment: Wireshark on a Kali Linux virtual machine.

### 1. Find the VM's IP address

Run `ip a` (or `ifconfig`) in the Kali terminal and note the address of your interface.

<img width="997" height="744" alt="Finding the VM's IP address" src="https://github.com/user-attachments/assets/de252717-b2d7-4296-8df8-1a5d81c5fab5" />
<img width="800" height="245" alt="Interface details" src="https://github.com/user-attachments/assets/2dcc2d8a-fc5b-46ef-98f9-b902e7ffb829" />

### 2. Start a capture

Double-click the `eth0` interface in Wireshark to begin capturing.

<img width="1172" height="256" alt="Starting a capture on eth0" src="https://github.com/user-attachments/assets/9e32bc6d-dd99-4d93-8be6-cccb6cf4d296" />

### 3. Generate traffic

Web browsing produces HTTP, HTTPS and DNS traffic. With the capture running, visit five websites in the browser.

<img width="713" height="33" alt="Browsing to generate traffic" src="https://github.com/user-attachments/assets/3f97aa04-efc0-49be-b087-4ba7e252aaf3" />

### 4. Stop the capture and analyse it

<img width="1499" height="216" alt="Stopped capture ready for analysis" src="https://github.com/user-attachments/assets/1be08f8b-cf2e-4875-bf58-49367d610096" />

## Next

The follow-up lab, [Suspicious and Malicious Traffic](../Suspicious%20and%20Malicious%20Traffic), is still to be written.
