# Infrastructure Repository

This repository contains the Infrastructure as Code (IaC) and Platform configuration for the Kubernetes environment.

## 1. Prerequisites
- AWS CLI configured
- Terraform installed
- Ansible installed

## 2. Infrastructure Provisioning (Terraform)
Navigate to `terraform/`:
```bash
cd terraform
terraform init
terraform apply
```
**Take note of the Outputs:** `master_ip`, `worker_ips`, `ssh_private_key_path`.

## 3. Configuration Management (Ansible)
Navigate to `ansible/`.
Create `inventory.ini` based on Terraform outputs:
```ini
[master]
<MASTER_IP> ansible_user=ec2-user ansible_ssh_private_key_file=../terraform/k3s-key.pem

[workers]
<WORKER_IP_1> ansible_user=ec2-user ansible_ssh_private_key_file=../terraform/k3s-key.pem
<WORKER_IP_2> ansible_user=ec2-user ansible_ssh_private_key_file=../terraform/k3s-key.pem
```

Run the playbook:
```bash
ansible-playbook -i inventory.ini playbook.yml
```
This will:
- Install Docker
- Install K3s (Master & Workers)
- Generate a `k3s_config` file in the current directory.

## 4. Platform Bootstrap
Copy the `k3s_config` to `~/.kube/config` or use it directly:
```bash
export KUBECONFIG=$(pwd)/k3s_config
```

Apply the platform manifests:
```bash
cd ../k8s-platform
kubectl apply -f 00-namespaces.yaml
kubectl apply -f 10-ingress-nginx.yaml
kubectl apply -f 20-monitoring-stack.yaml
```

## 5. Accessing Services
- **Ingress Controller**: K3s/Nginx will expose a NodePort (usually in 30000-32767 range). Check it with:
  ```bash
  kubectl get svc -n ingress-nginx
  ```
  Access your apps at `http://<NODE_IP>:<NODE_PORT>/`.

- **Grafana**:
  - URL: `http://<NODE_IP>:<NODE_PORT>/grafana` (via Ingress)
  - Creds: admin / admin (default if not changed)

## Resource Notes (Free Tier)
- Applications are limited to very low CPU/Memory requests.
- Instance Type: t3.micro (2 vCPU, 1GB RAM).
- K3s is configured to use Docker.
- Ingress NGINX is exposed via NodePort/HostNetwork.
