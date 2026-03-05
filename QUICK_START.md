# Dynamic Bicep Deployment - Quick Reference Guide

## 🎯 What You Can Do Now

Your infrastructure can now be deployed with **ANY combination of resources** by simply selecting different parameter files or adding custom parameters!

---

## 📋 Pre-configured Deployment Scenarios

### Scenario 1: RG + VNet Only (Minimal)
**When to use:** Testing, minimal infrastructure, development base

```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/minimal-deployment.bicepparam
```

**Resources Created:**
- ✅ Resource Group
- ✅ Spoke1 Virtual Network (10.1.0.0/16)

---

### Scenario 2: RG + VNet + App Service Plan + 2 App Services
**When to use:** Manager's requirement, web app deployments

```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam
```

**Resources Created:**
- ✅ Resource Group
- ✅ Spoke1 Virtual Network
- ✅ 1 App Service Plan (P1v2 - PremiumV2)
- ✅ 2 Web Apps

**Customize number of App Services:**
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam \
  --parameters appServiceInstanceCount=4
```

---

### Scenario 3: RG + All VNets + 3 VMs + Networking
**When to use:** Full hub-and-spoke architecture with VMs

```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vm-deployment.bicepparam
```

**Resources Created:**
- ✅ Resource Group
- ✅ Hub VNet + Spoke1 VNet + Spoke2 VNet
- ✅ VNet Peering (Hub ↔ Spoke)
- ✅ 3 Virtual Machines (with NICs, Public IPs)

**Deploy only 2 VMs instead of 3:**
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vm-deployment.bicepparam \
  --parameters vmCount=2
```

---

### Scenario 4: Everything (Complete Deployment)
**When to use:** Full production environment

```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/complete-deployment.bicepparam
```

**Resources Created:**
- ✅ Resource Group
- ✅ 3 Virtual Networks with Hub-and-Spoke topology
- ✅ VNet Peering
- ✅ 3 Virtual Machines
- ✅ Storage Account
- ✅ App Service Plan + 2 App Services
- ✅ Function App
- ✅ Network Security Groups + Public IPs

---

### Scenario 5: Development Environment (Minimal Cost)
**When to use:** Development/testing with minimal Azure costs

```bash
az deployment group create \
  --resource-group myproject-dev-rg \
  --template-file main.bicep \
  --parameters parameters/dev-environment.bicepparam
```

**Resources Created:**
- ✅ Resource Group
- ✅ Spoke1 Virtual Network
- ✅ Free-tier App Service Plan
- ✅ 1 Web App
- ✅ Storage Account

---

## 🎮 Custom Deployments (The Powerful Way!)

Mix and match any resources you want by providing custom parameters:

### Example 1: "I want RG + VNet + 3 App Services"
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters projectName='Custom' \
  --parameters deployResourceGroup=true \
  --parameters deployNetworking=true \
  --parameters deployAppService=true \
  --parameters deployVirtualMachines=false \
  --parameters deployStorage=false \
  --parameters appServiceInstanceCount=3
```

### Example 2: "I want RG + Hub VNet + 1 VM"
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters deployResourceGroup=true \
  --parameters deployNetworking=true \
  --parameters VnetSpoke1Enabled=false \
  --parameters VnetSpoke2Enabled=false \
  --parameters VnetHubEnabled=true \
  --parameters deployVirtualMachines=true \
  --parameters vmCount=1 \
  --parameters deployAppService=false \
  --parameters deployStorage=false
```

### Example 3: "Just add 1 more VM to existing deployment"
```bash
# Previous deployment had vmCount=2, now update to vmCount=3
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vm-deployment.bicepparam \
  --parameters vmCount=3
```

---

## 🔧 Parameter Cheat Sheet

| Parameter | Values | Purpose |
|-----------|--------|---------|
| `deployResourceGroup` | `true` / `false` | Create or skip RG |
| `deployNetworking` | `true` / `false` | Create/skip all network resources |
| `deployStorage` | `true` / `false` | Create/skip storage account |
| `deployAppService` | `true` / `false` | Create/skip app services |
| `deployFunctionApp` | `true` / `false` | Create/skip function app |
| `deployVirtualMachines` | `true` / `false` | Create/skip VMs |
| `VnetSpoke1Enabled` | `true` / `false` | Deploy Spoke1 VNet (10.1.0.0/16) |
| `VnetSpoke2Enabled` | `true` / `false` | Deploy Spoke2 VNet (10.2.0.0/16) |
| `VnetHubEnabled` | `true` / `false` | Deploy Hub VNet (10.0.0.0/16) |
| `enableVnetPeering` | `true` / `false` | Enable VNet peering |
| `vmCount` | `0-3` | Number of VMs to create |
| `appServiceInstanceCount` | `0-N` | Number of app services |
| `appServicePlanSkuName` | `F1`, `P1v2`, `B1`, etc. | App service tier |
| `location` | `uaenorth`, `eastus`, etc. | Azure region |
| `projectName` | Any string | Prefix for resource names |
| `environment` | `dev`, `staging`, `prod` | Environment identifier |

---

## 📊 What Gets Deployed in Each Scenario

```
┌─────────────────────────┬─────┬────────┬──────┬────────────┬──────┐
│ Component               │ Min │ VNet+  │ FullV│ Complete   │ Func │
│                         │     │AppSvc  │ M    │            │      │
├─────────────────────────┼─────┼────────┼──────┼────────────┼──────┤
│ Resource Group          │  ✓  │   ✓    │  ✓   │     ✓      │  ✓   │
│ VNets                   │  ✓  │   ✓    │  ✓   │     ✓      │  ✓   │
│ VNet Peering            │  ✗  │   ✗    │  ✓   │     ✓      │  ✓   │
│ Virtual Machines        │  ✗  │   ✗    │  ✓   │     ✓      │  ✗   │
│ App Service Plan        │  ✗  │   ✓    │  ✗   │     ✓      │  ✓   │
│ App Services            │  ✗  │   ✓    │  ✗   │     ✓      │  ✓   │
│ Function App            │  ✗  │   ✗    │  ✗   │     ✓      │  ✓   │
│ Storage Account         │  ✗  │   ✗    │  ✗   │     ✓      │  ✓   │
│ Public IPs              │  ✗  │   ✗    │  ✓   │     ✓      │  ✗   │
│ NICs                    │  ✗  │   ✗    │  ✓   │     ✓      │  ✗   │
└─────────────────────────┴─────┴────────┴──────┴────────────┴──────┘
```

---

## 🚀 Step-by-Step Instructions

### If Manager Says: "Deploy RG, VNet, 1 Plan, 2 App Services"

**Step 1:** Open PowerShell/Bash

**Step 2:** Navigate to project directory
```bash
cd d:\Bicep-Scripts\Modular-Approach
```

**Step 3:** Create Azure resource group
```bash
az group create --name myproject-rg --location uaenorth
```

**Step 4:** Deploy using pre-configured parameters
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam
```

**✅ Done!** Your infrastructure is deployed.

---

### If Manager Says: "I need 3 App Services instead of 2"

```bash
# Just add one parameter override:
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam \
  --parameters appServiceInstanceCount=3
```

---

### If Manager Says: "Add 1 more VM to the existing deployment"

```bash
# If you previously deployed with vmCount=3, just update:
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vm-deployment.bicepparam \
  --parameters vmCount=4  # Changed from 3 to 4
```

---

## ⚠️ Important Notes

1. **NSG Prerequisite** - The deployment expects an NSG named `bicep-nsg` to exist
   ```bash
   az network nsg create --resource-group myproject-rg --name bicep-nsg
   ```

2. **Admin Credentials** - Default is `vmadmin` / `Admin6565@@` (Change in production!)

3. **Validate Before Deploying**
   ```bash
   az deployment group validate \
     --resource-group myproject-rg \
     --template-file main.bicep \
     --parameters parameters/vnet-and-appservice.bicepparam
   ```

4. **Azure Costs** - Check Azure pricing calculator before deploying multiple resources

---

## 🎯 Common Requests

| Request | Parameter File | Command |
|---------|---|---------|
| Minimal setup for testing | `minimal-deployment.bicepparam` | See Scenario 1 |
| Your exact requirement (RG+Vnet+Apps) | `vnet-and-appservice.bicepparam` | See Scenario 2 |
| Full infrastructure | `complete-deployment.bicepparam` | See Scenario 4 |
| Development environment | `dev-environment.bicepparam` | See Scenario 5 |
| Hub-spoke with VMs | `vm-deployment.bicepparam` | See Scenario 3 |

---

## 📞 Need Help?

- **Validate syntax:** `az bicep build --file main.bicep`
- **Check deployment errors:** `az deployment group show --resource-group myproject-rg --name <deployment-name>`
- **View all outputs:** `az deployment group show --resource-group myproject-rg -o json`

---

## 🎉 Summary

Your infrastructure is now **fully dynamic**! You can:

✅ Create ANY combination of resources  
✅ Scale resources (add VMs, app services)  
✅ Use preset configurations  
✅ Override parameters on the fly  
✅ Deploy via Azure DevOps pipelines  
✅ Test, stage, and deploy to production  

**The power is in your hands!**
