PiHole DNS on NUC
====================
Doc: https://kubernetes-sigs.github.io/external-dns/v0.24.0/docs/tutorials/pihole/?utm_source=chatgpt.com
kubectl create secret generic pihole-password \
     --from-literal EXTERNAL_DNS_PIHOLE_USERNAME=admin \
    --from-literal EXTERNAL_DNS_PIHOLE_PASSWORD=alam 
   

apiVersion: v1
data:
  EXTERNAL_DNS_PIHOLE_PASSWORD: YWxhbQ==
  EXTERNAL_DNS_PIHOLE_USERNAME: YWRtaW4=
kind: Secret
metadata:
  name: pihole-password

vi /etc/pihole/pihole.toml
[dns]
interface = "enp86s0"
listeningMode = "ALL"

    restart pihole-FTL: sudo systemctl restart pihole-FTL