#!/usr/bin/env bash

IFACE="thunderbolt0"
PROFILE="netplan-thunderbolt0"

echo "Checking $IFACE connection..."

# Check interface exists
if ! ip link show "$IFACE" >/dev/null 2>&1; then
    echo "WARNING: $IFACE interface not found"
    exit 0
fi

# Get state of thunderbolt0 ONLY
STATE=$(nmcli -g GENERAL.STATE device show "$IFACE" 2>/dev/null)
STATE="${STATE%% *}"

echo "$IFACE current state: $STATE"

# Already connected
if [[ "$STATE" == "100" ]]; then
    echo "$IFACE is already connected, no recovery needed"
    exit 0
fi

echo "$IFACE is disconnected (state=$STATE), attempting recovery..."

# Ensure NetworkManager manages interface
echo "Enabling NetworkManager management for $IFACE..."
nmcli device set "$IFACE" managed yes

# Bring interface UP
echo "Bringing $IFACE UP..."
ip link set dev "$IFACE" up

# Reconnect existing Netplan profile
echo "Activating NetworkManager profile: $PROFILE"

if nmcli connection up "$PROFILE" ifname "$IFACE"; then
    echo "SUCCESS: $IFACE recovered successfully"
else
    echo "ERROR: Failed to recover $IFACE"
    exit 1
fi