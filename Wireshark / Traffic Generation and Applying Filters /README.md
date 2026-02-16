<h1> Wireshark is a powerful, open-source network protocol analyzer which can be used to analyse network traffic and identify suspicious or malicious network traffic. </h1>

## Learning Objectives

#### - Understand what Wireshark is used for and when packet capture is helpful.

#### - Learn how to start, stop, and save packet captures in Wireshark.

#### - Identify the difference between capture filters and display filters.

#### - Apply basic display filters to isolate specific network traffic (e.g., by IP, protocol, or port).

#### - Generate network traffic intentionally (e.g., using ping, web browsing, or simple client/server activity) and observe it in Wireshark.

#### - Inspect packet structure (Ethernet, IP, TCP/UDP headers) and interpret key fields.

#### - Save, export, and document packet captures for analysis or reporting.

<h2> Walkthrough </h2>
 
### I will start Wireshark on my Kali Linux VM and then find my ip by inputting ifconfig OR ip a in my Kali Linux terminal
<img width="997" height="744" alt="image" src="https://github.com/user-attachments/assets/de252717-b2d7-4296-8df8-1a5d81c5fab5" />
<img width="800" height="245" alt="image" src="https://github.com/user-attachments/assets/2dcc2d8a-fc5b-46ef-98f9-b902e7ffb829" />

## Double-click the interface of Wireshark that shows eth0 bar
<img width="1172" height="256" alt="image" src="https://github.com/user-attachments/assets/9e32bc6d-dd99-4d93-8be6-cccb6cf4d296" />

## Web browsing generates HTTP, HTTPS, and DNS traffic on the network. So I will generate a capture by starting a packet capture and then navigating to 5 websites using the web browser
<img width="713" height="33" alt="image" src="https://github.com/user-attachments/assets/3f97aa04-efc0-49be-b087-4ba7e252aaf3" />

## Stop the capture and analyze 
<img width="1499" height="216" alt="image" src="https://github.com/user-attachments/assets/1be08f8b-cf2e-4875-bf58-49367d610096" />
