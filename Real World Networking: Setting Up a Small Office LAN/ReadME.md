# Real-World Networking: Setting Up a Small Office LAN

In this lab I build a small office network, connect it with real cabling, assign IP addresses and test connectivity.

## Topology

Two PCs connect to one switch, and the switch connects to a router.

![Network topology](https://github.com/user-attachments/assets/9bec9bda-8fac-488d-8dd2-f165705b30a1)

## Task 1: Connect the cables

**Equipment:** 2 PCs, 1 switch, 1 router and 3 Ethernet cables.

![Equipment](https://github.com/user-attachments/assets/2c723d7e-30f6-45ff-86dd-2d44b51f0ec9)

1. Connect each PC to the switch with an Ethernet cable, for example PC1 to switch port Fa0/1 and PC2 to Fa0/2.

   > The setup may look different from the topology because the PC connections run through a patch panel.

   ![PC connections](https://github.com/user-attachments/assets/e2a2c160-5b6b-40a4-a73f-818b15a22389)

2. Use the third cable to connect the switch to the router's **G0/0** port.

   ![Switch to router](https://github.com/user-attachments/assets/c30a66e0-4147-47b1-b799-8f597a3c00aa)
   ![Completed cabling](https://github.com/user-attachments/assets/44eab36a-ad8f-4f64-be27-93bf285ae279)

## Task 2: Assign IP addresses

Give each PC and the router interface an IP address in the same subnet, as shown in the screenshots.

<img width="614" height="746" alt="Addressing, step 1" src="https://github.com/user-attachments/assets/d457277a-93d7-4eca-8d4b-919184f8a84c" />
<img width="939" height="588" alt="Addressing, step 2" src="https://github.com/user-attachments/assets/5e0e66a2-8106-4cb1-bcda-df1c017ec01e" />
<img width="2500" height="1563" alt="Addressing, step 3" src="https://github.com/user-attachments/assets/7cdc71ed-ac9e-4e1b-b897-106c3fd7f0e7" />
<img width="2500" height="1563" alt="Addressing, step 4" src="https://github.com/user-attachments/assets/217b6cf7-305d-441f-9378-8dcabd4d4953" />

## Task 3: Test connectivity

Ping the router from a PC to confirm the devices can communicate.

<img width="939" height="588" alt="Successful ping to the router" src="https://github.com/user-attachments/assets/53d2698e-3efc-48b2-8d91-e2c183a26756" />

## What I learned

- How PCs, a switch and a router connect and which cable goes where.
- Why devices on one LAN need addresses in the same subnet.
- How to check connectivity with `ping`.
