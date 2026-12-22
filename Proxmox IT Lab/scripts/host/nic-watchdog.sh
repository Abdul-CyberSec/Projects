#!/bin/bash
# Brings enp2s0 back if the Intel I226-V link drops (added 22 Dec 2026)
IF=enp2s0
[ "$(cat /sys/class/net/$IF/carrier 2>/dev/null)" = "1" ] && exit 0
sleep 20
[ "$(cat /sys/class/net/$IF/carrier 2>/dev/null)" = "1" ] && exit 0
logger -t nic-watchdog "$IF link down: bouncing interface"
ip link set $IF down; sleep 2; ip link set $IF up; sleep 15
[ "$(cat /sys/class/net/$IF/carrier 2>/dev/null)" = "1" ] && { logger -t nic-watchdog "$IF back after bounce"; exit 0; }
logger -t nic-watchdog "$IF still down: reloading igc driver"
modprobe -r igc && modprobe igc; sleep 5; ifreload -a
sleep 10; logger -t nic-watchdog "$IF carrier now $(cat /sys/class/net/$IF/carrier 2>/dev/null)"
