# Enterprise Terraform — Azure IaaS

Production-grade Azure infrastructure using Terraform. Secrets in Key Vault, private networking via Azure Bastion, remote state in Azure Storage, and GitHub Actions CI/CD with a mandatory approval gate for prod.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│  bootstrap/  (run once)                                             │
│  ┌──────────────────────┐   ┌───────────────────────────────────┐  │
│  │ Storage Account      │   │ Azure Key Vault                   │  │
│  │ └─ tfstate container │   │ ├─ dev-admin-username             │  │
│  │    ├─ dev/tf.tfstate │   │ ├─ dev-admin-password             │  │
│  │    └─ prod/tf.tfstate│   │ ├─ dev-linux-ssh-public-key       │  │
│  └──────────────────────┘   │ ├─ prod-admin-username            │  │
│                             │ ├─ prod-admin-password             │  │
│                             │ └─ prod-linux-ssh-public-key       │  │
│                             └───────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────┐
│  env/dev  (10.10.0.0/16)            │
│  ┌────────────────────────────────┐  │
│  │ AzureBastionSubnet (10.10.2/26)│  │
│  │ └─ Azure Bastion (browser SSH) │  │
│  ├────────────────────────────────┤  │
│  │ vm-subnet (10.10.1.0/24)       │  │   ← NSG blocks all internet inbound
│  │ ├─ Linux VM  (private IP only) │  │
│  │ └─ Windows VM (private IP only)│  │
│  └────────────────────────────────┘  │
└──────────────────────────────────────┘

┌──────────────────────────────────────┐
│  env/prod  (10.20.0.0/16)           │  ← non-overlapping for VNet peering
│  (same structure, larger VMs,        │
│   Premium SSD, Standard Bastion)     │
└──────────────────────────────────────┘
```

---

## Directory Structure

```
terraform/
├── .github/workflows/
│   ├── tf-dev.yml          # Plan on PR → Apply on merge to main
│   └── tf-prod.yml         # Plan → Manual approval → Apply
│
├── bootstrap/              # Run ONCE to create shared infra
│   ├── main.tf             # Storage account + Key Vault + secrets
│   ├── variables.tf
│   ├── outputs.tf
│   └── bootstrap.tfvars.example
│
├── modules/
│   ├── network/            # VNet, VM subnet, Bastion subnet, NSG, Bastion host
│   ├── linux_vm/           # Ubuntu 22.04, SSH-key auth, no public IP
│   └── windows_vm/         # Windows Server 2019, no public IP
│
├── env/
│   ├── dev/
│   │   ├── backend.tf      # Remote state key: dev/terraform.tfstate
│   │   ├── providers.tf    # Pinned provider versions
│   │   ├── main.tf         # Reads secrets from KV, wires modules
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── terraform.tfvars  # Non-secret values only (safe to commit)
│   └── prod/               # Same structure; larger SKUs, Premium SSD
│
├── .gitignore
└── README.md
```

---

## Getting Started

### Prerequisites

- Terraform >= 1.5.0
- Azure CLI (`az login`)
- An Azure subscription

### Step 1 — Bootstrap (one-time)

```bash
cd bootstrap

# Copy and fill in the example vars (never commit the real file)
cp bootstrap.tfvars.example bootstrap.tfvars
vim bootstrap.tfvars

terraform init
terraform apply -var-file=bootstrap.tfvars
```

Note the outputs — you'll need them in the next step:

```
storage_account_name      = "myapptfstateabc123"
key_vault_name            = "myapp-kv-abc123"
bootstrap_resource_group_name = "myapp-bootstrap-rg"
```

### Step 2 — Update Environment Config

Edit `env/dev/backend.tf` and `env/dev/terraform.tfvars` — replace the `REPLACE_WITH_BOOTSTRAP_OUTPUT` placeholders.

Do the same for `env/prod/`.

### Step 3 — Deploy Dev

```bash
cd env/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### Step 4 — Connect to VMs (Azure Bastion)

VMs have no public IPs. Connect via the Azure Portal:

1. Open the Azure Portal → Virtual Machines → select the VM
2. Click **Connect → Bastion**
3. Enter the username (from Key Vault) and either the SSH key or password

---

## CI/CD Setup (GitHub Actions)

### 1. Create a Service Principal with OIDC

```bash
# Create app registration
APP_ID=$(az ad app create --display-name "terraform-cicd" --query appId -o tsv)
SP_OID=$(az ad sp create --id $APP_ID --query id -o tsv)

# Assign Contributor on subscription
az role assignment create \
  --assignee $SP_OID \
  --role Contributor \
  --scope /subscriptions/<SUBSCRIPTION_ID>

# Add federated credential for GitHub OIDC (dev branch)
az ad app federated-credential create --id $APP_ID --parameters '{
  "name": "github-main",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:<org>/<repo>:ref:refs/heads/main",
  "audiences": ["api://AzureADTokenExchange"]
}'
```

### 2. Add GitHub Secrets

In your repository → Settings → Secrets → Actions:

| Secret | Value |
|---|---|
| `AZURE_CLIENT_ID` | App Registration client ID |
| `AZURE_TENANT_ID` | Azure AD tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Azure subscription ID |

### 3. Configure Prod Environment Protection

In GitHub → Settings → Environments → **prod**:

- Add **Required reviewers** (your senior engineers / ops team)
- Set a **Deployment wait timer** (e.g. 5 minutes to allow cancellation)

Now any push that triggers the prod workflow will pause at the apply job until a reviewer approves it.

---

## Security Decisions

| Area | Original | Enterprise |
|---|---|---|
| Secrets | `Password@123456` in code | Key Vault only — never in `.tf` files |
| VM access | Public IP + open SSH/RDP | Private IP + Azure Bastion (browser-based) |
| NSG | `source = "*"` (internet) | `source = VirtualNetwork` only |
| State | Local file | Azure Blob Storage with versioning + soft-delete |
| Auth (CI/CD) | n/a | OIDC — no stored credentials |
| Provider version | Unpinned | `~> 3.100` (reproducible builds) |
| OS disk | `Standard_LRS` | `StandardSSD_LRS` (dev) / `Premium_LRS` (prod) |
| VM identity | None | System-assigned managed identity |

---

## Rotating Secrets

Secrets are rotated entirely in Key Vault — Terraform is not involved:

```bash
# Rotate dev admin password
az keyvault secret set \
  --vault-name myapp-kv-abc123 \
  --name dev-admin-password \
  --value "NewStrongPassword!"

# The next terraform plan/apply picks up the new value automatically
```

---

## Module Reference

### `modules/network`

| Variable | Description | Default |
|---|---|---|
| `vnet_address_space` | VNet CIDR | required |
| `vm_subnet_prefix` | VM subnet CIDR | required |
| `bastion_subnet_prefix` | Bastion subnet (min /26) | required |
| `bastion_sku` | `Basic` or `Standard` | `Basic` |

### `modules/linux_vm`

| Variable | Description |
|---|---|
| `ssh_public_key` | SSH public key (from Key Vault) |
| `vm_size` | Azure SKU |
| `os_disk_type` | `Standard_LRS` / `StandardSSD_LRS` / `Premium_LRS` |
| `custom_data` | Cloud-init script (plain text) |

### `modules/windows_vm`

| Variable | Description |
|---|---|
| `admin_password` | Password (from Key Vault) |
| `vm_size` | Azure SKU |
| `os_disk_type` | `Standard_LRS` / `StandardSSD_LRS` / `Premium_LRS` |
"# terraform-enterprise" 
