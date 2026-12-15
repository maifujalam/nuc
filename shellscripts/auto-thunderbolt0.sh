#!/usr/bin/env bash

IFACE="thunderbolt0"

# Check interface exists
if ! ip link show "$IFACE" >/dev/null 2>&1; then
    echo "thunderbolt0 interface not found"
    exit 0
fi

# Get state of thunderbolt0 ONLY
STATE=$(nmcli -g GENERAL.STATE device show "$IFACE" 2>/dev/null)
STATE="${STATE%% *}"

# Already connected
if [[ "$STATE" == "100" ]]; then
    echo "thunderbolt0 is already connected, no recovery needed"
    exit 0
fi

logger -t thunderbolt-recover \
    "$IFACE state=$STATE, attempting recovery"

# Ensure NetworkManager manages interface
nmcli device set "$IFACE" managed yes

# Bring interface UP
ip link set dev "$IFACE" up

# Reconnect the existing Netplan profile
nmcli connection up "netplan-thunderbolt0" \
    ifname "$IFACE" || \
    logger -t thunderbolt-recover "Recovery failed"