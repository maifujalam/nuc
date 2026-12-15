a. sudo vi /etc/systemd/system/thunderbolt-startup.service

[Unit]
Description=Apply Netplan configuration at startup
Wants=NetworkManager.service
After=NetworkManager.service

[Service]
Type=oneshot
ExecStart=/usr/sbin/netplan apply
TimeoutStartSec=60

[Install]
WantedBy=multi-user.target

b. sudo systemctl daemon-reload
c. sudo systemctl enable thunderbolt-startup.service