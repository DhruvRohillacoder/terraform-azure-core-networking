# Terraform Azure Core Networking

A small reusable Terraform root module for an Azure core network foundation. It creates a resource group, a virtual network, public/private subnets, subnet-specific Network Security Groups (NSGs), inbound rules, and subnet-to-NSG associations using the AzureRM provider `~> 4.0`.

## Architecture

```text
                         Azure subscription
┌─────────────────────────────────────────────────────────────────┐
│ Resource Group                                                  │
│ ┌──────────────────────── VNet 10.0.0.0/16 ───────────────────┐ │
│ │                                                             │ │
│ │  Public subnet                           Private subnet      │ │
│ │  10.0.1.0/24                             10.0.2.0/24         │ │
│ │  ┌───────────────────┐                   ┌────────────────┐ │ │
│ │  │ Public NSG        │                   │ Private NSG    │ │ │
│ │  │ SSH: trusted CIDR │── SSH / HTTP ────►│ SSH, HTTP from │ │ │
│ │  │ HTTP: Internet    │                   │ public subnet  │ │ │
│ │  └───────────────────┘                   └────────────────┘ │ │
│ └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

The `modules/core-networking` child module owns the VNet, subnets, NSGs, rules, and associations; the root module creates the resource group and passes in configuration. No virtual machines, public IPs, route tables, NAT gateways, or gateways are provisioned. In Azure, a subnet described as “public” does not automatically receive a public IP or internet route; the label describes the intended tier and NSG policy.

## Prerequisites

- Terraform CLI `>= 1.5.0`.
- An Azure subscription and permission to create resource groups, VNets, subnets, NSGs, rules, and associations.
- Azure CLI installed and authenticated (`az login`) or another AzureRM-supported authentication method.
- The AzureRM provider obtains the target subscription from `ARM_SUBSCRIPTION_ID` or supported Azure CLI context. For automation, prefer an identity with least privilege and securely provided credentials.

Check versions and sign in:

```bash
terraform version
az login
az account set --subscription "<subscription-id-or-name>"
export ARM_SUBSCRIPTION_ID="<subscription-id>"
```

## Configure

Clone the repository, then create a local variable file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` before planning:

- Set `resource_group_name` and `location` for your environment.
- Replace `ssh_source_cidr` (`203.0.113.10/32` is a documentation-only address) with a trusted administrator IP/CIDR. The module rejects `0.0.0.0/0` for SSH.
- Change subnet prefixes if they conflict with existing or peered networks. Both subnet CIDRs must fit within the VNet address space and must not overlap.
- Adjust tags to match your organization's policies.

The public NSG allows TCP/22 only from `ssh_source_cidr` and TCP/80 from Azure's `Internet` service tag. The private NSG allows TCP/22 and TCP/80 only when the source is the public subnet. NSGs also retain Azure's default rules; no HTTPS rule or application resources are created.

## Deploy

Initialize providers and modules:

```bash
terraform init
```

Format and validate the configuration:

```bash
terraform fmt -recursive -check
terraform validate
```

Review the proposed resources, then apply the saved plan:

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

Terraform prints the resource group, VNet, subnet, and NSG IDs as outputs. The saved plan may contain sensitive configuration; do not commit it. After applying, remove it when no longer needed:

```bash
rm -f tfplan
```

## Outputs

- `resource_group_name`, `resource_group_id`
- `virtual_network_id`, `virtual_network_address_space`
- `public_subnet_id`, `private_subnet_id`
- `public_nsg_id`, `private_nsg_id`

## Cleanup

Destroy only after confirming that the state points to the intended subscription and environment:

```bash
terraform plan -destroy
terraform destroy
```

This removes the resource group and the networking resources managed by this configuration. Any resources later added to this resource group may also be removed if they are tracked as part of the Terraform-managed group; review the destroy plan before approval. Remove local working artifacts if desired:

```bash
rm -rf .terraform
rm -f terraform.tfstate terraform.tfstate.backup tfplan
```

Keep `.terraform.lock.hcl` under version control so future initializations use the reviewed provider selections.

## State and operational safety

- The default backend stores state locally. State can contain sensitive data; do not commit `terraform.tfstate`, plan files, or real `.tfvars` files. For teams, configure a secured remote backend with access control, encryption, and locking.
- Never open SSH to `0.0.0.0/0`. Use a trusted fixed address or managed access path. HTTP is intentionally internet-accessible on the public-facing NSG; restrict it if the workload does not need public HTTP.
- Validate address-space and subnet ranges against existing VNets, peering, VPNs, and on-premises networks before applying.
- This is a networking foundation only, not a complete production landing zone. Review policy, logging, DDoS protection, routing, private endpoints, and service-specific requirements before production use.
- `terraform destroy` is destructive. Inspect the plan and use the correct workspace, subscription, and state before confirming.
