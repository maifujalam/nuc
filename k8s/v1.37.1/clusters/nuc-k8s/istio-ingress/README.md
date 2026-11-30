Install Istio Base chart for CRD resources:

helm repo add istio https://istio-release.storage.googleapis.com/charts
helm -n istio-ingress install istio-crd istio-official/base --create-namespace --version 1.30.3