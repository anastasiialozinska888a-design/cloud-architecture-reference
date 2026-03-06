# Cloud Architecture Reference — 3-Tier Application

Production-grade Infrastructure as Code (Terraform) implementing a secure, auto-scaling 3-tier web application across **AWS**, **GCP**, and **Azure**. Each implementation is functionally equivalent and follows cloud-provider best practices.

---

## Architecture Overview

The 3-tier pattern separates concerns into three independently scalable layers:

```
┌──────────────────────────────────────────────────────────────────┐
│                        TIER 1 — PRESENTATION                     │
│   CDN  ──►  WAF  ──►  Load Balancer (HTTPS)                     │
└──────────────────────────┬───────────────────────────────────────┘
                           │ (private subnets only)
┌──────────────────────────▼───────────────────────────────────────┐
│                        TIER 2 — APPLICATION                      │
│   Auto Scaling Group / MIG / VMSS  (min 2, max 6 instances)     │
│   CPU-based autoscaling  ──  Health checks  ──  Rolling deploys  │
└──────────────────────────┬───────────────────────────────────────┘
                           │ (data subnets, no public access)
┌──────────────────────────▼───────────────────────────────────────┐
│                        TIER 3 — DATA                             │
│   PostgreSQL (managed, HA in prod)  +  Redis (TLS, in-memory)   │
└──────────────────────────────────────────────────────────────────┘
```

---

## AWS Architecture

```
Internet
   │
   ▼
┌─────────────────┐
│   CloudFront    │  CDN + TLS termination
│   (global PoP)  │
└────────┬────────┘
         │ HTTPS only
┌────────▼────────────────────────────────────────┐
│              VPC (10.0.0.0/16)                  │
│                                                 │
│  Public Subnets (AZ-a, AZ-b)                   │
│  ┌─────────────────────────────────────────┐   │
│  │  Application Load Balancer              │   │
│  │  NAT Gateway (x2, per AZ)              │   │
│  └───────────────┬─────────────────────────┘   │
│                  │                              │
│  Private Subnets (AZ-a, AZ-b)                  │
│  ┌───────────────▼─────────────────────────┐   │
│  │  Auto Scaling Group                     │   │
│  │  ┌──────────┐  ┌──────────┐             │   │
│  │  │ EC2 app  │  │ EC2 app  │  (min 2)    │   │
│  │  └──────────┘  └──────────┘             │   │
│  └───────────────┬─────────────────────────┘   │
│                  │                              │
│  Data Subnets (AZ-a, AZ-b)                     │
│  ┌───────────────▼─────────────────────────┐   │
│  │  Aurora PostgreSQL (writer + reader)    │   │
│  │  ElastiCache Redis (TLS)               │   │
│  └─────────────────────────────────────────┘   │
└─────────────────────────────────────────────────┘
```

**AWS Services used:**
| Layer | Service | Purpose |
|---|---|---|
| CDN | CloudFront | Global caching, TLS, DDoS edge protection |
| Load Balancer | ALB | Path routing, health checks, SSL offload |
| Compute | EC2 (ASG) | Auto-scaling app servers |
| Database | Aurora PostgreSQL | Managed relational DB, automated failover |
| Cache | ElastiCache Redis | Session store, query cache |
| Networking | VPC, NAT GW, SG | Isolation, egress, micro-segmentation |

---

## GCP Architecture

```
Internet
   │
   ▼
┌──────────────────────┐
│  Cloud CDN           │  Anycast IP, global caching
│  Cloud Armor (WAF)   │  OWASP rules, rate limiting
└──────────┬───────────┘
           │
┌──────────▼──────────────────────────────────────┐
│              VPC (custom mode)                  │
│                                                 │
│  Public Subnet                                  │
│  ┌──────────────────────────────────────────┐  │
│  │  Global HTTP(S) Load Balancer            │  │
│  └──────────────────┬───────────────────────┘  │
│                     │                           │
│  Private Subnet (Cloud NAT egress)              │
│  ┌──────────────────▼───────────────────────┐  │
│  │  Managed Instance Group (Regional)       │  │
│  │  ┌──────────┐  ┌──────────┐             │  │
│  │  │  GCE VM  │  │  GCE VM  │  (min 2)    │  │
│  │  └──────────┘  └──────────┘             │  │
│  └──────────────────┬───────────────────────┘  │
│                     │                           │
│  Data Subnet (Private Google Access)            │
│  ┌──────────────────▼───────────────────────┐  │
│  │  Cloud SQL PostgreSQL (HA in prod)       │  │
│  │  Memorystore Redis (TLS)                 │  │
│  └──────────────────────────────────────────┘  │
└─────────────────────────────────────────────────┘
```

**GCP Services used:**
| Layer | Service | Purpose |
|---|---|---|
| CDN + WAF | Cloud CDN + Cloud Armor | Global edge, OWASP protection |
| Load Balancer | Global HTTP(S) LB | Anycast, cross-region |
| Compute | GCE MIG + Autoscaler | Regional auto-scaling |
| Database | Cloud SQL PostgreSQL | Managed, automated backups |
| Cache | Memorystore Redis | Fully managed Redis |
| Networking | VPC, Cloud NAT, Firewall | Private egress, tag-based rules |

---

## Azure Architecture

```
Internet
   │
   ▼
┌──────────────────────┐
│  Azure CDN / Front   │  Global POP, caching, TLS
│  Door (optional)     │
└──────────┬───────────┘
           │
┌──────────▼──────────────────────────────────────┐
│              VNet (10.0.0.0/16)                 │
│                                                 │
│  Public Subnet                                  │
│  ┌──────────────────────────────────────────┐  │
│  │  Application Gateway (WAF_v2)            │  │
│  │  Built-in WAF — OWASP 3.2               │  │
│  └──────────────────┬───────────────────────┘  │
│                     │                           │
│  Private Subnet (NSG controlled)                │
│  ┌──────────────────▼───────────────────────┐  │
│  │  VM Scale Set (VMSS)                     │  │
│  │  ┌──────────┐  ┌──────────┐             │  │
│  │  │ Linux VM │  │ Linux VM │  (min 2)    │  │
│  │  └──────────┘  └──────────┘             │  │
│  └──────────────────┬───────────────────────┘  │
│                     │                           │
│  Data Subnet (delegated, private DNS)           │
│  ┌──────────────────▼───────────────────────┐  │
│  │  PostgreSQL Flexible Server (ZR in prod) │  │
│  │  Azure Cache for Redis (TLS 1.2)         │  │
│  └──────────────────────────────────────────┘  │
└─────────────────────────────────────────────────┘
```

**Azure Services used:**
| Layer | Service | Purpose |
|---|---|---|
| CDN | Azure CDN / Front Door | Global acceleration, TLS |
| Load Balancer | Application Gateway WAF_v2 | L7 routing, built-in WAF |
| Compute | VMSS + Monitor Autoscale | Auto-scaling with health repair |
| Database | PostgreSQL Flexible Server | Zone-redundant HA in prod |
| Cache | Azure Cache for Redis | Managed Redis, TLS enforced |
| Networking | VNet, NSG, Private DNS | Isolation, delegated subnets |

---

## Security Model

All three implementations share the same security principles:

| Control | Implementation |
|---|---|
| Network isolation | 3 subnet tiers — public / private / data |
| Least privilege | App servers cannot be reached from internet directly |
| Encryption in transit | TLS 1.2+ enforced on all endpoints and data connections |
| Encryption at rest | All managed storage encrypted by default |
| WAF | OWASP CRS rules applied at the edge |
| Secrets | Sensitive variables marked `sensitive = true`, never in state plaintext |
| Deletion protection | Enabled for prod databases |
| Backup retention | 30 days in prod, 7 days in dev |

---

## Cost Estimates (dev environment, eu-west / europe region)

> Estimates are approximate. Actual costs depend on traffic, storage growth, and data transfer.

### AWS — eu-west-1 (Ireland)

| Resource | Spec | Monthly (~USD) |
|---|---|---|
| EC2 (2x t3.small) | 2 vCPU, 2 GB RAM each | $30 |
| ALB | 1 LCU baseline | $18 |
| NAT Gateway (2x) | ~10 GB/mo transfer | $70 |
| Aurora PostgreSQL | db.t3.medium, 1 writer | $55 |
| ElastiCache Redis | cache.t3.micro | $15 |
| CloudFront | 1 TB transfer/mo | $85 |
| **Total** | | **~$273/mo** |

### GCP — europe-west1 (Belgium)

| Resource | Spec | Monthly (~USD) |
|---|---|---|
| GCE (2x e2-small) | 2 vCPU, 2 GB RAM each | $25 |
| Global LB | 1 rule, 5 forwarding rules | $20 |
| Cloud NAT | ~10 GB/mo | $10 |
| Cloud SQL | db-g1-small, SSD | $50 |
| Memorystore Redis | 1 GB BASIC | $35 |
| Cloud CDN | 1 TB transfer/mo | $80 |
| **Total** | | **~$220/mo** |

### Azure — West Europe (Netherlands)

| Resource | Spec | Monthly (~USD) |
|---|---|---|
| VMSS (2x Standard_B2s) | 2 vCPU, 4 GB RAM each | $70 |
| Application Gateway WAF_v2 | 2 CU baseline | $180 |
| PostgreSQL Flexible | GP_Gen5_2, 32 GB | $120 |
| Azure Cache for Redis | C1 Standard | $55 |
| Azure CDN | 1 TB transfer/mo | $75 |
| **Total** | | **~$500/mo** |

### Cost Summary

| Cloud | Dev/mo | Notes |
|---|---|---|
| AWS | ~$273 | NAT Gateway dominates; Graviton instances can cut 20% |
| GCP | ~$220 | Most cost-effective at this scale |
| Azure | ~$500 | App Gateway WAF_v2 minimum cost is high; Front Door can be cheaper for global apps |

---

## Provider Trade-offs

### When to choose AWS

- Widest service breadth and global region availability
- Strongest ecosystem for enterprises already on AWS
- Best-in-class managed services (Aurora, ElastiCache)
- Preferred when: compliance requirements dictate AWS certification coverage

### When to choose GCP

- Most competitive pricing at small-to-medium scale
- Stronger Kubernetes (GKE Autopilot) if containers are the direction
- BigQuery + data analytics integrations
- Preferred when: data-heavy workloads or Google Workspace shops

### When to choose Azure

- Mandatory for Microsoft-stack organisations (Active Directory, .NET, Windows VMs)
- Best hybrid cloud story (Azure Arc, ExpressRoute + on-prem AD)
- Strong compliance portfolio (FedRAMP, ISO, HIPAA)
- Preferred when: enterprise with existing Microsoft licensing or on-prem AD

### Feature comparison

| Feature | AWS | GCP | Azure |
|---|---|---|---|
| CDN global PoPs | 450+ | 170+ | 200+ |
| Managed PostgreSQL HA | Aurora (Multi-AZ) | Cloud SQL HA | Flexible Server ZR |
| Autoscaling speed | ~3 min | ~2 min | ~5 min |
| WAF included in LB | No (separate) | Yes (Cloud Armor) | Yes (App GW WAF_v2) |
| Private networking | VPC, SG | VPC, Firewall tags | VNet, NSG |
| Terraform provider maturity | Excellent | Excellent | Good |
| Free tier (dev use) | Best | Generous | Limited |

---

## Repository Structure

```
cloud-architecture-reference/
├── README.md                        ← this file
├── aws/
│   ├── provider.tf
│   ├── main.tf                      ← root module (CloudFront, SNS)
│   ├── variables.tf
│   ├── outputs.tf
│   └── modules/
│       ├── networking/              ← VPC, subnets, NAT, security groups
│       ├── compute/                 ← ALB, ASG, launch template
│       └── database/                ← Aurora PostgreSQL, ElastiCache
├── gcp/
│   ├── provider.tf
│   ├── main.tf                      ← root module (monitoring, alerts)
│   ├── variables.tf
│   ├── outputs.tf
│   └── modules/
│       ├── networking/              ← VPC, subnets, Cloud NAT, firewall
│       ├── compute/                 ← MIG, autoscaler, Global LB
│       └── database/                ← Cloud SQL, Memorystore
└── azure/
    ├── provider.tf
    ├── main.tf                      ← root module (wires all modules)
    ├── variables.tf
    ├── outputs.tf
    └── modules/
        ├── networking/              ← VNet, subnets, NSG
        ├── compute/                 ← App Gateway WAF, VMSS, autoscale
        └── database/                ← PostgreSQL Flexible, Redis Cache
```

---

## Usage

### Prerequisites

- Terraform >= 1.5
- Provider CLI authenticated: `aws configure` / `gcloud auth` / `az login`

### Deploy AWS

```bash
cd aws
terraform init
terraform plan -var="db_username=admin" -var="db_password=CHANGE_ME"
terraform apply
```

### Deploy GCP

```bash
cd gcp
terraform init
terraform plan -var="project_id=my-project" -var="db_user=admin" -var="db_password=CHANGE_ME"
terraform apply
```

### Deploy Azure

```bash
cd azure
terraform init
terraform plan -var="db_admin_login=admin" -var="db_admin_password=CHANGE_ME" -var="ssh_public_key=$(cat ~/.ssh/id_rsa.pub)"
terraform apply
```

> Never commit `terraform.tfvars` files containing passwords. Use environment variables (`TF_VAR_db_password`) or a secrets manager in CI/CD.

---

## Design Decisions

**Why two NAT Gateways on AWS?**
One per AZ ensures the app tier survives an AZ failure without losing internet egress. The cost (~$32/mo each) is justified in production. In dev, a single NAT Gateway in one AZ is sufficient.

**Why Aurora instead of RDS single instance?**
Aurora provides automatic failover in under 30 seconds with no connection string change. The reader endpoint enables read scaling without application changes.

**Why WAF_v2 on Azure Application Gateway instead of Azure Front Door?**
For single-region deployments, Application Gateway WAF_v2 keeps traffic inspection within the region. Azure Front Door is better for multi-region active-active patterns.

**Why Redis over database-level caching?**
Redis provides sub-millisecond latency for session data, rate limiting counters, and hot query results. All three cloud implementations enforce TLS and disable plaintext ports.

**Why `sensitive = true` on database outputs?**
Terraform state is readable by anyone with state bucket access. Marking outputs sensitive prevents accidental exposure in CI/CD logs while still allowing downstream modules to consume the values.
