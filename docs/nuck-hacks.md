1. Enable WiFi:
a. sudo rfkill list all
b. sudo rfkill unblock wlan 
c. sudo nmcli radio wifi on
d. nmcli radio wifi
2. Enable connect wifi: 
a. sudo nmcli connection show
b. sudo ip link set dev wlo1 up