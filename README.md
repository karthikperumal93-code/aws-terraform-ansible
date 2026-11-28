# aws-terraform-ansible
# Infrastructure as Code on AWS: Terraform + Ansible

Provisions a VPC, security group and EC2 server on AWS with **Terraform**, then configures the server and deploys a containerized Flask app with **Ansible**. The whole environment can be destroyed and rebuilt from code with a few commands.

The app is the Flask service from the companion project: [flask-cicd-aws](https://github.com/karthikperumal93-code/flask-cicd-aws).

## Architecture

```mermaid
flowchart LR
    Dev[Laptop: Terraform + Ansible] -->|terraform apply| AWS
    subgraph AWS[AWS ap-southeast-2]
        IGW[Internet Gateway] --> RT[Route table]
        RT --> SUB[Public subnet 10.0.1.0/24]
        subgraph VPC[VPC 10.0.0.0/16]
            SUB --> EC2[EC2 Ubuntu 24.04 + Docker]
            SG[Security group: SSH from my IP, HTTP 80]
        end
    end
    Dev -->|ansible-playbook over SSH| EC2
    HUB[Docker Hub image] --> EC2
    User[Browser] -->|HTTP 80| IGW
```

## Tech stack

Terraform, Ansible, AWS (VPC, EC2, security groups, key pairs), Docker, Ubuntu 24.04, WSL2

## What each tool does

| Tool | Responsibility |
|---|---|
| **Terraform** | Creates the infrastructure: VPC, subnet, internet gateway, route table, security group, SSH key pair and EC2 instance |
| **Ansible** | Configures the server: installs Docker, starts it, pulls the app image and runs the container on port 80, then checks `/health` |

## What gets created

- VPC (`10.0.0.0/16`) with one public subnet, internet gateway and route table
- Security group: SSH (22) allowed **only from my IP**, HTTP (80) from anywhere
- SSH key pair (public key uploaded; the private key never enters Terraform or Git)
- EC2 `t3.micro` running the latest Ubuntu 24.04 image, with IMDSv2 required

## Repository layout

```
aws-terraform-ansible/
├── terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   └── outputs.tf
├── ansible/
│   ├── playbook.yml
│   └── inventory.example.ini
├── docs/            # screenshots
└── README.md
```

## Prerequisites

- AWS account and an IAM user with EC2 permissions, configured with `aws configure`
- Terraform 1.5 or newer
- WSL2 with Ubuntu and Ansible (Ansible does not run natively on Windows)
- An SSH key pair: `ssh-keygen -t ed25519 -f ~/.ssh/tf-flask-key -N ""`

## Usage

**1. Provision the infrastructure**

```bash
cd terraform
# create terraform.tfvars (not committed) containing your public IP:
# allowed_ssh_cidr = "<your-ip>/32"
terraform init
terraform plan
terraform apply
```

**2. Point Ansible at the new server**

```bash
cp ansible/inventory.example.ini ansible/inventory.ini
# replace <SERVER_PUBLIC_IP> with the public_ip output from Terraform
```

**3. Configure and deploy**

```bash
cd ansible
ansible web -i inventory.ini -m ping
ansible-playbook -i inventory.ini playbook.yml
```

**4. Verify**

Open `http://<public_ip>/health`. It should return `{"status":"ok"}`.

**5. Tear down**

```bash
cd terraform
terraform destroy
```

## Results

- Full environment (8 AWS resources) created in about 30 seconds with `terraform apply`
- Server configured and app deployed in about [X] minutes with one playbook run
- **Idempotent:** a second playbook run reports `changed=0`
- **Repeatable:** destroyed everything and rebuilt it from code only. Rebuild time: [X] minutes

## Screenshots

![Terraform plan](docs/terraform-plan.png)
![Terraform apply](docs/terraform-apply.png)
![AWS console](docs/aws-console.png)
![Ansible first run](docs/ansible-first-run.png)
![Ansible second run, idempotent](docs/ansible-second-run.png)
![Live app](docs/live-app.png)

## Design decisions

- **Own VPC instead of the default one**, so every network component is defined in code.
- **SSH limited to a single IP** instead of the whole internet.
- **IMDSv2 required** on the instance.
- **Private key generated locally** and only the public half uploaded, so no secret appears in Terraform state.
- **State, variables file and inventory with a real IP are excluded from Git** (`.gitignore`).
- **Terraform for infrastructure, Ansible for configuration**, so each tool does one job.

## Known limitations and improvements

- The SSH rule uses one IP, so it must be updated and re-applied when my IP changes. Production would use AWS Systems Manager Session Manager and no open SSH port at all.
- Terraform state is local. A team setup would use a remote backend (S3 with state locking).
- No HTTPS. Next step would be a load balancer with a certificate.
- Single server, no auto scaling or redundancy.
- The Ansible playbook could be split into roles, and the pipeline from the companion project could run `terraform plan` on pull requests.