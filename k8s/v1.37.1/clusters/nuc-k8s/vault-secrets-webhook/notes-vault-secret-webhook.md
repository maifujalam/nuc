1. Make sure vault is installed and running in your Kubernetes cluster. You can check the status of the vault pod using the following command:

```bash
kubectl get pods -n vault
```
2. Login to vault pod
  a. export VAULT_SKIP_VERIFY=true
  b. vault status 
  c. vault login  [ pastet the token]`
3. Enable kubernestes auth method in vault using the following command:

```bash
vault auth enable kubernetes
```
4. vault auth list
5. Create a secret folder: vault secrets enable -path=secrets kv-v2
6. Create a readonly policy for the secret folder: vault policy write read-only - <<EOF
path "secrets/*" {
  capabilities = ["read"]
}
EOF
7. Create a role for the kubernetes all service account in all namespaces to access the secret folder: 

    vault write auth/kubernetes/config \
    kubernetes_host="https://${KUBERNETES_SERVICE_HOST}:${KUBERNETES_SERVICE_PORT}" \
    kubernetes_ca_cert=@/var/run/secrets/kubernetes.io/serviceaccount/ca.crt

    vault write auth/kubernetes/role/vault-readonly \
    bound_service_account_names='*' \
    bound_service_account_namespaces='*' \
    policies=read-only

8. Verify kubernetes auth config: vault read auth/kubernetes/config

Validate:
1. vault kv put secrets/demosecret/aws AWS_SECRET_ACCESS_KEY=dummy-secret-1111
2. vault kv get secrets/demosecret/aws
3. k apply -f vault-test.yaml