# Azure Cloud Environment Setup with Terraform

## Introduction
This project utilizes Terraform to define and provision a cloud environment within Microsoft Azure. It's designed to demonstrate the creation of a secure, scalable, and highly available virtual architecture suitable for a variety of applications.

## Architecture Overview
The infrastructure consists of a set of interconnected virtual resources managed by Terraform:

- **Virtual Machines (VMs):** Four Ubuntu 22.04 LTS instances, where one is exposed to the internet and the others are isolated within a private network.
- **Virtual Network:** A single private virtual network (10.0.0.0/16) for inter-instance communication.
- **Subnet:** A private subnet (10.0.1.0/24) within the virtual network.
- **Network Security Groups (NSGs):** Two security groups to regulate access to the VMs, one for public-facing services and another for private network communications.
- **Public IP:** A static public IP associated with VM1 to enable direct internet connectivity.

## Resources Deployed

**VM1 (Public Gateway):**
- Connected to public_sg security group
- Has a static public IP for internet access
- Open ports: 22 (SSH) and 80 (HTTP) from anywhere
- Acts as a jump box/bastion host to access private VMs
- Private IP: Dynamically assigned from 10.0.1.0/24

**VMs 2-4 (Private):**
- Connected to private_sg security group
- No public internet access; only communicate within the private network
- Open ports: All ports are open within the private network (10.0.1.0/24)
- Can only be accessed via VM1 (jump box)
- Private IPs: Dynamically assigned from 10.0.1.0/24

**Network Security Groups:**
- `public-sg`: Allows SSH (22) and HTTP (80) traffic from any IP address
- `private-sg`: Allows all traffic within the private network (10.0.1.0/24)

**Virtual Network and Subnet:**
- Virtual Network: 10.0.0.0/16
- Private Subnet: 10.0.1.0/24
- All VMs are connected to the same subnet for internal communication

## Prerequisites
- Terraform installed on your local machine (v1.0+)
- Azure CLI installed and configured
- Active Azure subscription
- SSH key pair generated (public key at `/Users/junaidsadiq/downloads/myVM_key.pub`)
- Basic knowledge of Terraform and Azure operations

## Installation & Configuration

1. Clone the repository and navigate to its directory:

```bash
git clone https://github.com/Junaid-sadiq/azure-cloud-terraform.git
cd azure-cloud-terraform
```

2. Login to Azure:

```bash
az login
```

3. Initialize Terraform:

```bash
terraform init
```

4. Review the planned changes:

```bash
terraform plan
```

5. Apply the configuration:

```bash
terraform apply
```

6. Note the output values (public IP, private IPs, etc.)

## Accessing the VMs

### SSH into VM1 (Public Gateway)

After deployment, use the public IP from the Terraform output:

```bash
ssh adminuser@<VM1_PUBLIC_IP>
```

Example:
```bash
ssh adminuser@20.4.58.216
```

### SSH into Private VMs (VM2, VM3, VM4)

Since VM2-4 don't have public IPs, you need to SSH through VM1 as a jump box.

**Option 1: SSH from VM1**

First, SSH into VM1, then from VM1 SSH to the private VMs:

```bash
# SSH into VM1
ssh adminuser@20.4.58.216

# From VM1, SSH to VM2
ssh adminuser@10.0.1.4

# From VM1, SSH to VM3
ssh adminuser@10.0.1.7

# From VM1, SSH to VM4
ssh adminuser@10.0.1.6
```

**Option 2: SSH ProxyJump (One Command)**

Use SSH ProxyJump to connect directly from your local machine:

```bash
# SSH to VM2 via VM1
ssh -J adminuser@20.4.58.216 adminuser@10.0.1.4

# SSH to VM3 via VM1
ssh -J adminuser@20.4.58.216 adminuser@10.0.1.7

# SSH to VM4 via VM1
ssh -J adminuser@20.4.58.216 adminuser@10.0.1.6
```

**Option 3: Configure SSH Config File**

Add this to your `~/.ssh/config` file for easier access:

```
Host vm1
    HostName 20.4.58.216
    User adminuser
    IdentityFile /Users/junaidsadiq/downloads/myVM_key

Host vm2
    HostName 10.0.1.4
    User adminuser
    ProxyJump vm1
    IdentityFile /Users/junaidsadiq/downloads/myVM_key

Host vm3
    HostName 10.0.1.7
    User adminuser
    ProxyJump vm1
    IdentityFile /Users/junaidsadiq/downloads/myVM_key

Host vm4
    HostName 10.0.1.6
    User adminuser
    ProxyJump vm1
    IdentityFile /Users/junaidsadiq/downloads/myVM_key
```

Then simply use:
```bash
ssh vm1  # Connect to VM1
ssh vm2  # Connect to VM2 via VM1
ssh vm3  # Connect to VM3 via VM1
ssh vm4  # Connect to VM4 via VM1
```

## Terraform Outputs

After deployment, Terraform provides the following outputs:

- `vm1_public_ip`: Public IP address of VM1
- `vm1_private_ip`: Private IP address of VM1
- `vm2_private_ip`: Private IP address of VM2
- `vm3_private_ip`: Private IP address of VM3
- `vm4_private_ip`: Private IP address of VM4
- `ssh_connection_command`: Ready-to-use SSH command for VM1
- `private_network_cidr`: Private network CIDR block

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

## Cost Considerations

This setup uses `Standard_B1s` VMs which are eligible for Azure free tier (750 hours/month for the first 12 months). Monitor your usage to stay within free tier limits

