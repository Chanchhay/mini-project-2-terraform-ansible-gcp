# Setting up Jenkins, Sonarqube, nexus infrastructure with terraform in gcp and Ansible for configuration

## First setup the required things before provisioning the infra
1. inside terraform.tfvars setup project id, region, zone, ssh user, and restricted host for ssh into the machines
```
project_id = "your gcp project id"
region     = "asia-southeast1"
zone       = "asia-southeast1-a"

ssh_user     = "ubuntu"
ssh_key_path = "~/.ssh/devops.pub" # generate from the command ssh-keygen -t ed25519 -f ~/.ssh/devops -C "devops-mini-project"
admin_cidr   = "curl ifconfig.me/32"
```
2. Authenticate with GCP before running terraform

```bash
gcloud auth login
gcloud auth application-default login
```

3. Make sure the Compute Engine API is enabled in your GCP project.

## Provision the infrastructure with Terraform

1. Go inside the terraform directory

```bash
cd terraform-task-1/gcp
```

2. Initialize and provision the infrastructure

```bash
terraform init
terraform plan
terraform apply
```

3. Check the public and private IP addresses of the machines

```bash
terraform output
```

Terraform will also automatically generate `inventory.ini` and `ansible.cfg` inside the `ansible-task-2` directory.

## Configure the machines with Ansible

1. Go inside the ansible directory

```bash
cd ../../ansible-task-2
```

2. Install the required ansible collections

```bash
ansible-galaxy collection install -r requirements.yml
```

3. Configure the application variables inside `group_vars/all.yml` such as the application versions, domain names and database configuration.

4. Setup Ansible Vault to store the SonarQube database password. If the encrypted file does not exist yet, create it using:

```bash
ansible-vault create group_vars/sonarqube.yml
```

Put the following variable inside the file:

```yaml
---
sonar_db_password: "YOUR_STRONG_DATABASE_PASSWORD"
```

Save and exit. Ansible will automatically encrypt the file.

5. Create `.vault_pass` and put the vault password inside it.

```bash
nano .vault_pass
chmod 600 .vault_pass
```

If `sonarqube.yml` is already encrypted, use its existing vault password.

The generated `ansible.cfg` will use this file to automatically decrypt the variables during execution.

**Note:** Do not push `.vault_pass` to GitHub.

6. Test the connection to all machines

```bash
ansible all -m ping
```

## Install the applications

Run the following playbooks to install Docker, Jenkins, SonarQube, Nexus and NGINX.

```bash
ansible-playbook playbooks/docker.yml
ansible-playbook playbooks/jenkins.yml
ansible-playbook playbooks/sonarqube.yml
ansible-playbook playbooks/nexus.yml
ansible-playbook playbooks/nginx.yml
```

## Setup domain names and HTTPS

1. Configure the DNS records to point to the corresponding public IP addresses or load balancer IP.
2. Make sure the domain names match the configuration inside `group_vars/all.yml`.
3. Run the Certbot playbook for Jenkins after the DNS record is configured and port 80 is publicly accessible.

```bash
ansible-playbook playbooks/certbot.yml
```

## Bonus: Setup Traefik reverse proxy

Deploy Traefik on the proxy machines using the bonus playbook.

```bash
ansible-playbook -i inventory.ini ../bonus-task/site.yml
```

Verify that both Traefik instances are healthy in the GCP Load Balancer and that SonarQube and Nexus are accessible through their domain names.

## Destroy the infrastructure

After finishing the testing, destroy the infrastructure to avoid unnecessary GCP charges.

```bash
cd ../terraform-task-1/gcp
terraform destroy
```
