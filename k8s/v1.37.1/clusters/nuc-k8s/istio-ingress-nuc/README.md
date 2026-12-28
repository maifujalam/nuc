Install Istio CRD resources using Helm chart:
```bash
helm repo add istio https://istio-release.storage.googleapis.com/charts
helm -n istio-ingress install istio-crd istio/base --create-namespace --version 1.32.1
```