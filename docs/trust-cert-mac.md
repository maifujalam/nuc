# Trust Certificate for macOS in Browser.

To trust a self-signed certificate in macOS, follow these steps:

1. Get the root cert: 
k get secret -n cert-manager selfsigned-root-ca-secret  -o jsonpath='{.data.ca\.crt}' | base64 -d  > cert-manager-ca.crt

2. Install root ca on mac: 
sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain cert-manager-ca.crt
3. Validate the cert is trusted:
security verify-cert -c cert-manager-ca.crt
Restart Chrome.

