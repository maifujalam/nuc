## nuc
This project have code to configure NUC to run as a server for my home server for personal projects.

Preconfigure:
- Install Ubuntu Server 26.04 LTS on the NUC.
- Connect the NUC with thunderbolt cable to the main server (my mac).
- In MAC Static IP is configured at 192.168.10.1 with netmast 255.255.255.0 and dns 8.8.8.8
- IN NUC Static IP is configured at 192.168.10.2 with netmast 255.255.255.0 with below netplan.Stored at /etc/netplan/thunderbolt.yaml and apply with netplan apply command.
  ```yaml
network:
  version: 2
  renderer: NetworkManager
  ethernets:
    thunderbolt0:
      dhcp4: false
      addresses:
        - 172.16.0.2/16
      optional: true
      networkmanager:
        passthrough:
          connection.autoconnect: "true"
          ipv4.never-default: "true"
  ```
  - sudo chmod 600 /etc/netplan/thunderbolt.yaml
  - sudo netplan generate && sudo netplan apply
  - sudo systemctl restart NetworkManager
  - MAC (192.16810.1) can ping NUC (192.168.10.2)
  - For display sharing connect with HDMI.
  - [Optional] For virtual display sharing connect with NUC, connect with dummy hdmi dongle. This is just to trick the NUC GPU to think that it has a display connected.
  - Enable gnome-display-sharing on the NUC with the following settings:
    - Desktop Sharing and Remotre Control enabled.
    - Port: 3390
    - Username: alam
    - Password: (leave blank)
  - Conenct with Windows App (form MAC) with user alam and no password.Screen sharing should work fine.

==== Setup K8s cluster on NUC ====
1. Run ansible playbook for master setup: nuc/ansible/master/master.yaml
2. Run ansible playbook for worker-{1,2,3} setup: nuc/ansible/worker-{1,2,3}/worker{1,2,3}.yaml
3. Run Defaault app(CNI,ArgoCD) setup playbook: nuc/ansible/apps/apps.yaml
4. Open Nodeport service of ArgoCD and install Apps in below order:
   - metrics-server
   - Cert-manager [ Skip the service monitor,later we will do it]
   - Istio
   - Istio-ingress
   - MetalLB
   - ArgoCD (Srvice file install with kubectl)
   - RookCeph
   - Hashicorp vault
   - Grafana
   - VM (Fix metrics etcd,kube-controller,kube-scheduler)
   - blackbox-exporter
   - jenkins
  
Get the route details:
ip route get 10.8.0.1