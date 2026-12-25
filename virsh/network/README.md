Create NUC network:-
1. List networks:
virsh net-list --all
2. Create a new nat network:
   a. sudo virsh net-define vm-nat.xml
   b. sudo virsh net-autostart vm-nat
   c. sudo virsh net-start vm-nat

3. Create a new bridge network:
   a. sudo virsh net-define vm-local.xml
   b. sudo virsh net-autostart vm-local
   c. sudo virsh net-start vm-local


To destroy NIC:
sudo virsh net-undefine vm-nat
sudo virsh net-destroy  vm-nat


Fix DNS:
resolvectl query registry.k8s.io
cat /etc/resolv.conf

sudo virsh net-list --all
sudo systemctl stop openvpn-client@nuc.service
sudo virsh net-start vm-nat
sudo systemctl start --now openvpn-client@nuc.service
sudo systemctl restart vm-autostart.service
sudo systemctl status vm-autostart.service
cat /etc/resolv.conf
resolvectl status



sudo virsh -c qemu:///system list --all
vagrant global-status
vagrant global-status --prune


3. Make MAC pinagle to NUC VMS:
    a. Add route to the MAC: sudo route -n add -net 192.168.100.0/24 192.168.10.2
    b. Validate the route:  netstat -rn | grep 192.168.100

        On VM of the NUC[Important]:
        So,when the VM receives the packet from the MAC, it will forward it to the NUC, which will then forward it to the MAC.

        sudo apt install iptables-persistent net-tools
        sudo netfilter-persistent save

        Anable IPv4 forwarding on the NUC VM:
        cat /proc/sys/net/ipv4/ip_forward

sudo tee /etc/sysctl.d/99-vm-routing.conf > /dev/null <<EOF
net.ipv4.ip_forward = 1
EOF
        echo "net.ipv4.ip_forward = 1" | sudo tee /etc/sysctl.d/99-vm-routing.conf


    c. On the NUC VM, add a route to the MAC network via the bridge interface (eth1):
    sudo ip route add 192.168.10.0/24 via 192.168.100.1 dev eth1  [ Temporary add ]
    ip route get 192.168.10.1  [ Validate the route,it shpuld be:  192.168.10.1 via 192.168.100.1 dev eth1 src 192.168.100.10 uid 1000  ]

    sudo sysctl --system

    Permanent route add to the MAC network via the bridge interface (eth1):
     Below roue does:
     a. If packet comes from any vm,reply via vm-local instead vm-nat
     b. If packet comes from nuc,reply via vm-local instead vm-nat
     c. If packet comes from aws-bastion tunnel,reply via vm-local instead vm-nat
    sudo tee /etc/netplan/99-vm-routing.yaml > /dev/null <<'EOF'
    network:
      version: 2
      ethernets:
        eth1:
          nameservers:
            addresses:
              - 192.168.0.10
          routes:
            - to: 192.168.10.0/24
              via: 192.168.100.1
            - to: 192.168.1.0/24
              via: 192.168.100.1
            - to: 192.168.0.0/24
              via: 192.168.100.1
            - to: 10.8.0.0/24
              via: 192.168.100.1
    EOF

    Description:
    We are overriding the default route (on nuc vm),in which, if any packet receied on VM from MAC, it used to forward via eth0,which is the NAT Interface.
    We dont wat to forward to eth0,but rather frward to eth1, which is the bridge interface, so that it can reach back to the MAC.

    vagrant@ubuntu2204:~$ route -n
    Kernel IP routing table
    Destination     Gateway         Genmask         Flags Metric Ref    Use Iface
    0.0.0.0         192.168.50.1    0.0.0.0         UG    100    0        0 eth0
    192.168.10.0    192.168.100.1   255.255.255.0   UG    0      0        0 eth1  <== Should be present
    192.168.50.0    0.0.0.0         255.255.255.0   U     100    0        0 eth0
    192.168.50.1    0.0.0.0         255.255.255.255 UH    100    0        0 eth0
    192.168.100.0   0.0.0.0         255.255.255.0   U     0      0        0 eth1

So, any packet want to reach to 192.168.10.0/24 network, it should be forwarded to 192.168.100.1 through eth1

4. On NUC:
sudo iptables -I FORWARD 1 -i thunderbolt0 -o vm-local -s 192.168.10.0/24 -d 192.168.100.0/24 -j ACCEPT
sudo iptables -I FORWARD 1 -i vm-local -o thunderbolt0 -s 192.168.100.0/24 -d 192.168.10.0/24 -j ACCEPT
sudo netfilter-persistent save
sudo netfilter-persistent reload


sudo nft insert rule inet filter forward iifname "thunderbolt0" oifname "vm-local" counter accept
sudo nft insert rule inet filter forward iifname "vm-local" oifname "thunderbolt0" counter accept

Note: to delete a iptable rule of Forward chin:
  sudo iptables -nvL FORWARD --line-number
  iptables -D FORWARD <rule_number>

VERY IMPORTANT:
SWITCH BETWEEN BRIDGE TO WIFI AUTOMATIC: sh nuc/virsh/network/iptables/mac-iptable.sh
SWITCH BETWEEN BRIDGE TO WIFI MANUAL:
1. Check the network route: netstat -rn
2. On mac delete the static route to NUC VM: sudo route -n delete 192.168.100.0/24
3. Then add the route as below:-
   a. If using WIFI for connecting NUC: sudo route -n add -net 192.168.100.0/24 192.168.1.69 [ not working because nc need to return back]



On NUC make sure this rules exist:
Switch to sudo.
iptables -nvL FORWARD --line-number

# Wi-Fi -> VM
iptables -I FORWARD 1 -i wlo1 -o vm-local -s 192.168.1.0/24 -d 192.168.100.0/24 -j ACCEPT
# VM -> Wi-Fi
iptables -I FORWARD 2 -i vm-local -o wlo1 -s 192.168.100.0/24 -d 192.168.0.0/24 -j ACCEPT

# Thunderbolt -> VM
iptables -I FORWARD 3 -i thunderbolt0 -o vm-local -s 192.168.10.0/24 -d 192.168.100.0/24 -j ACCEPT
# VM -> Thunderbolt replies
iptables -I FORWARD 4 -i vm-local -o thunderbolt0 -s 192.168.100.0/24 -d 192.168.10.0/24 -j ACCEPT

# VPN -> VM
iptables -I FORWARD 5 -i tun0 -o vm-local -j ACCEPT
# VM -> VPN replies
iptables -I FORWARD 6 -i vm-local -o tun0 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT


ssh-keygen -f '/home/alam/.ssh/known_hosts' -R 'master'

sudo iptables -nvL -t nat --line-number

Resolve DNS issue on NUC VM:
sudo resolvectl dnssec eth0 no
sudo netplan apply