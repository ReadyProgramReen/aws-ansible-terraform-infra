# AWS Multi-Node Infrastructure with Terraform and Ansible

This project provisions a multi-node AWS infrastructure using Terraform and automates the configuration of those nodes using Ansible. The goal was to move beyond manually clicking through the AWS console and instead define, provision, and configure cloud infrastructure entirely through code.

## What This Project Does

Four EC2 instances are provisioned on AWS — three web servers and one Ansible control node. Terraform handles the provisioning using a reusable EC2 module, and Ansible handles the configuration by SSHing into each web server from the control node and installing NGINX. The entire process, from infrastructure creation to software deployment, is automated and reproducible.

## Project Structure

```
aws-ansible-terraform-infra/
├── terraform/
│   ├── main.tf                  # Provisions all 4 EC2 instances
│   ├── outputs.tf               # Exposes public IPs of all instances
│   └── modules/
│       └── ec2/
│           ├── main.tf          # EC2 resource definition
│           ├── variable.tf      # Input variables for the module
│           └── outputs.tf       # Module outputs (instance ID and public IP)
└── ansible/
    ├── ansible.cfg              # Ansible configuration (disables host key checking)
    ├── inventory.ini.example    # Inventory template — copy and fill in real IPs
    └── playbook.yml             # Installs and starts NGINX on all web servers
```

## Prerequisites

Before running this project you need the following installed and configured:

- Terraform
- AWS CLI configured with valid IAM credentials (`aws configure`)
- An AWS key pair created and downloaded as a `.pem` file
- Ansible installed on the control node (handled automatically — see setup steps below)

## How to Use This Project

**Step 1 — Provision the infrastructure**

Navigate into the terraform directory and initialize, then apply:

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

This creates four EC2 instances on AWS. After apply completes, run `terraform output` to get the public IPs of all instances.

**Step 2 — Copy your SSH key to the control server**

```bash
scp -i ~/ansible-key.pem ~/ansible-key.pem ubuntu@<CONTROL_SERVER_IP>:~/.ssh/
```

**Step 3 — SSH into the control server**

```bash
ssh -i ~/ansible-key.pem ubuntu@<CONTROL_SERVER_IP>
```

**Step 4 — Install Ansible on the control server**

```bash
sudo apt update
sudo apt install ansible -y
ansible --version
```

**Step 5 — Set up the inventory file**

Copy the example inventory file and fill in the real IP addresses of your three web servers:

```bash
cp inventory.ini.example inventory.ini
nano inventory.ini
```

**Step 6 — Verify connectivity**

```bash
ansible -i inventory.ini webservers -m ping
```

All three web servers should return a `pong` response confirming Ansible can reach them.

**Step 7 — Run the playbook**

```bash
ansible-playbook -i inventory.ini playbook.yml
```

Ansible will connect to each web server, update the package cache, install NGINX, and start the service. The entire process takes about 60 seconds.

**Step 8 — Verify NGINX is running**

SSH into any web server and check the service status:

```bash
ssh -i ~/.ssh/ansible-key.pem ubuntu@<WEB_SERVER_IP>
sudo systemctl status nginx
```

You should see `Active: active (running)`.

**Step 9 — Tear down the infrastructure**

When you are done, destroy all provisioned resources to avoid unnecessary AWS charges:

```bash
cd terraform
terraform destroy
```

## Key Design Decisions

The three web servers are provisioned using Terraform's `for_each` iterator rather than three separate module blocks. This means if you need to change the instance type or AMI across all web servers, you change it in one place and it applies everywhere. The control server is intentionally kept as a separate module block because it serves a different architectural role and should never be conflated with the web server group.

The real `inventory.ini` file is excluded from version control via `.gitignore` because it contains live infrastructure IP addresses. The committed `inventory.ini.example` provides the structure without exposing real values, which is the correct pattern for any configuration file that varies between environments.

## Technologies Used

- Terraform for infrastructure provisioning
- Ansible for configuration management
- AWS EC2 for compute
- NGINX as the web server
- Ubuntu 22.04 as the base OS on all instances
