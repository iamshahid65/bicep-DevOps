# Deployment Scenarios & Resources Reference

## 📊 Complete Resource Matrix

This document shows exactly which resources are created in each deployment scenario.

---

## Scenario 1: Minimal (RG + VNet Only)
**Parameter File:** `minimal-deployment.bicepparam`

**Use Case:** Testing, development base, minimal infrastructure

### Resources Created:
```
✓ Resource Group
  - Name: MyProject-dev-rg
  - Location: uaenorth

✓ Virtual Network (Spoke1)
  - Name: MyProject-Spoke1-Vnet
  - Address Space: 10.1.0.0/16
  - Subnets:
    └─ Spoke1Subnet1 (10.1.1.0/24)
    └─ Spoke1Subnet2 (10.1.2.0/24)
```

### Command:
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/minimal-deployment.bicepparam
```

### Estimated Cost: Very Low (~$10-20/month)

---

## Scenario 2: RG + VNet + App Services (Manager's Requirement)
**Parameter File:** `vnet-and-appservice.bicepparam`

**Use Case:** Web application deployment, standard web workload

### Resources Created:
```
✓ Resource Group
  - Name: MyProject-staging-rg
  - Location: uaenorth

✓ Virtual Network (Spoke1)
  - Name: MyProject-Spoke1-Vnet
  - Address Space: 10.1.0.0/16
  - Subnets:
    └─ Spoke1Subnet1 (10.1.1.0/24)
    └─ Spoke1Subnet2 (10.1.2.0/24)

✓ App Service Plan
  - Name: MyProject-AppServicePlan
  - SKU: P1v2 (PremiumV2)
  - Kind: Linux
  - Instances: 1

✓✓ App Services (2 instances)
  - Name: MyProject-WebApp1
  - Name: MyProject-WebApp2
  - Runtime: PYTHON|3.9

✓ Network Security Group (existing)
  - Name: bicep-nsg
```

### Command:
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam
```

### Custom: Deploy 4 App Services instead of 2
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam \
  --parameters appServiceInstanceCount=4
```

### Estimated Cost: Medium (~$150-200/month)

---

## Scenario 3: Hub-Spoke with VMs
**Parameter File:** `vm-deployment.bicepparam`

**Use Case:** Enterprise network topology with virtual machines

### Resources Created:
```
✓ Resource Group
  - Name: MyProject-prod-rg
  - Location: uaenorth

✓✓✓ Virtual Networks (Hub + 2 Spokes)

  Hub VNet:
  - Name: MyProject-Hub-Vnet
  - Address Space: 10.0.0.0/16
  - Subnets:
    └─ HubSubnet1 (10.0.10.0/24)

  Spoke1 VNet:
  - Name: MyProject-Spoke1-Vnet
  - Address Space: 10.1.0.0/16
  - Subnets:
    └─ Spoke1Subnet1 (10.1.1.0/24)
    └─ Spoke1Subnet2 (10.1.2.0/24)

  Spoke2 VNet:
  - Name: MyProject-Spoke2-Vnet
  - Address Space: 10.2.0.0/16
  - Subnets:
    └─ Spoke2Subnet1 (10.2.1.0/24)
    └─ Spoke2Subnet2 (10.2.2.0/24)

✓✓✓ VNet Peering (6 connections)
  - Hub ↔ Spoke1 (bidirectional)
  - Hub ↔ Spoke2 (bidirectional)
  - Spoke1 ↔ Hub (part of above)
  - Spoke2 ↔ Hub (part of above)

✓✓✓ Virtual Machines (3 instances)
  - Name: MyProject-VM1 (in Spoke1)
  - Name: MyProject-VM2 (in Spoke2)
  - Name: MyProject-VM3 (in Hub)
  - VM Size: Standard_D2s_v3
  - OS: Windows Server 2022

✓✓✓ Network Interfaces
  - myNic1 (attached to VM1)
  - myNic2 (attached to VM2)
  - myNic3 (attached to VM3)

✓✓✓ Public IP Addresses
  - MyProject-PublicIp1 (for VM1)
  - MyProject-PublicIp2 (for VM2)
  - MyProject-PublicIp3 (for VM3)

✓ Network Security Group (existing)
  - Name: bicep-nsg
```

### Command:
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vm-deployment.bicepparam
```

### Custom: Deploy only 1 VM instead of 3
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vm-deployment.bicepparam \
  --parameters vmCount=1
```

### Estimated Cost: High (~$400-600/month)

---

## Scenario 4: Complete Deployment (All Resources)
**Parameter File:** `complete-deployment.bicepparam`

**Use Case:** Full production infrastructure with all services

### Resources Created:
```
✓ Resource Group
  - Name: MyProject-prod-rg
  - Location: uaenorth

[ALL from Scenario 3 - VM deployment, PLUS:]

✓ Storage Account
  - Name: st<unique-id>
  - Tier: Standard
  - Redundancy: LRS (Locally Redundant Storage)
  - Blob Public Access: Disabled

✓ App Service Plan
  - Name: MyProject-AppServicePlan
  - SKU: P1v2 (PremiumV2)
  - Kind: Linux

✓✓ App Services (2 instances)
  - Name: MyProject-WebApp1
  - Name: MyProject-WebApp2
  - Runtime: PYTHON|3.9

✓ Function App
  - Name: MyProject-FunctionApp
  - Runtime: Python 4
  - Storage: Connected to storage account above
  - Public Network Access: Disabled
```

### Complete Resource Count:
- 1 Resource Group
- 3 Virtual Networks
- 6 Subnets (2+2+1)
- 4 VNet Peeringings
- 1 Storage Account
- 3 Virtual Machines
- 3 Network Interfaces
- 3 Public IP Addresses
- 1 App Service Plan
- 2 App Services
- 1 Function App
- 1 NSG (referenced)

**Total: 27 resources**

### Command:
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/complete-deployment.bicepparam
```

### Estimated Cost: Very High (~$1,000-1,500/month)

---

## Scenario 5: Development Environment
**Parameter File:** `dev-environment.bicepparam`

**Use Case:** Low-cost development and testing

### Resources Created:
```
✓ Resource Group
  - Name: MyProject-Dev-rg
  - Location: uaenorth

✓ Virtual Network (Spoke1)
  - Name: MyProject-Spoke1-Vnet
  - Address Space: 10.1.0.0/16
  - Subnets:
    └─ Spoke1Subnet1 (10.1.1.0/24)

✓ App Service Plan
  - Name: MyProject-AppServicePlan
  - SKU: F1 (Free tier)
  - Instances: Shared

✓ App Service (1 instance)
  - Name: MyProject-WebApp1
  - Runtime: PYTHON|3.9
  - Tier: Free (no SLA, shared resources)

✓ Storage Account
  - Name: st<unique-id>
  - Tier: Standard
  - Redundancy: LRS
```

### Command:
```bash
az deployment group create \
  --resource-group myproject-dev-rg \
  --template-file main.bicep \
  --parameters parameters/dev-environment.bicepparam
```

### Estimated Cost: Very Low (~$5-15/month - F1 app service is free)

---

## 🎯 Quick Decision Guide

### Choose **Minimal** if you:
- Want to test Bicep deployment
- Need just a VNet for future expansion
- Have a very tight budget

### Choose **RG + VNet + App Services** if you:
- Need to host website/web applications
- Want standard production-ready app hosting
- Don't need virtual machines
- **This is the manager's requirement!**

### Choose **Hub-Spoke with VMs** if you:
- Need enterprise network topology
- Host applications on VMs directly
- Plan multi-site connectivity
- Require isolated network segments

### Choose **Complete Deployment** if you:
- Want everything: VMs, web apps, functions, storage
- Building comprehensive enterprise solution
- Have sufficient budget
- Need maximum connectivity options

### Choose **Development Environment** if you:
- Developing/testing on a budget
- F1 app service tier meets your needs
- Don't need premium features
- Want cost-effective dev/test environment

---

## 💰 Cost Comparison Summary

| Scenario | Est. Monthly Cost | VM Count | App Services | Storage | Best For |
|----------|-----|----------|---------|---------|----------|
| Minimal | $10-20 | 0 | 0 | 0 | Testing, Base |
| VNet+App | $150-200 | 0 | 2 | 0 | Web Apps |
| VMs | $400-600 | 3 | 0 | 0 | VMs |
| Complete | $1,000-1,500 | 3 | 2 | 1 | All-In-One |
| Dev | $5-15 | 0 | 1 (Free) | 1 | Dev Testing |

*Costs are estimates and may vary by region and usage*

---

## 🚀 Resource Naming Convention

All resources follow a consistent naming pattern:

```
{ProjectName}-{ResourceType}{Instance}
```

Examples with ProjectName='MyProject':
- Resource Group: `MyProject-dev-rg`
- VNet: `MyProject-Spoke1-Vnet`
- VM: `MyProject-VM1`
- App Service Plan: `MyProject-AppServicePlan`
- Web App: `MyProject-WebApp1`
- Storage Account: `st12345678bcdef` (unique string)

You can customize **ProjectName** in parameters:
```bash
--parameters projectName='CustomerABC'
```

---

## 📝 Network Address Summary

| VNet | Address Space | Subnets | Used For |
|------|---|---------|----------|
| Hub | 10.0.0.0/16 | HubSubnet1 (10.0.10.0/24) | Hub VM |
| Spoke1 | 10.1.0.0/16 | Spoke1Subnet1 (10.1.1.0/24)<br/>Spoke1Subnet2 (10.1.2.0/24) | Spoke1 VM, Future |
| Spoke2 | 10.2.0.0/16 | Spoke2Subnet1 (10.2.1.0/24)<br/>Spoke2Subnet2 (10.2.2.0/24) | Spoke2 VM, Future |

All VNets are peered for inter-vnet communication.

---

## 🔗 Resource Dependencies

```
Resource Group
├── Virtual Networks (independent)
│   ├── Spoke1 VNet
│   ├── Spoke2 VNet
│   └── Hub VNet
├── VNet Peering (depends on VNets)
├── Storage Account (independent)
├── App Service Plan (independent)
├── Web Apps (depends on App Service Plan)
├── Function App (depends on Storage Account + App Service Plan)
├── Public IPs (independent)
├── Network Interfaces (depends on VNets)
├── Virtual Machines (depends on Network Interfaces)
└── Network Security Group (external - must pre-exist)
```

---

## ⚠️ Important Prerequisites

1. **Azure Subscription** - Active subscription with quota for resources
2. **Resource Group** - Will be created automatically if not exists
3. **NSG** - You must have a security group named `bicep-nsg` OR modify the template
4. **Permissions** - User must have contributor role in subscription/RG
5. **Quotas** - Check subscription limits for:
   - Virtual Machines
   - App Service Plans
   - Storage Accounts
   - VNets & Subnets

---

## 📞 What if I need something different?

**Custom Resource Counts:**
```bash
--parameters vmCount=5 appServiceInstanceCount=10
```

**Different Azure Region:**
```bash
--parameters location='eastus'
```

**Different App Service Tier:**
```bash
--parameters appServicePlanSkuName='B2' appServicePlanSkuTier='Basic'
```

**Disable Specific Resources:**
```bash
--parameters deployFunctionApp=false deployVirtualMachines=true
```

---

## 📊 Migration Path

If you start small and need to expand:

```
Start with Minimal
    ↓
Add VNet + App Services
    ↓
Add Virtual Machines
    ↓
Add Storage + Function App
    ↓
Complete Deployment
```

Each upgrade reuses existing resources—no need to recreate!

