# Modular Bicep Infrastructure as Code Project

## Overview
This project provides a fully dynamic infrastructure deployment system using Bicep. You can deploy different combinations of Azure resources by selecting appropriate parameter files or providing custom parameters.

## Project Structure

```
├── main.bicep                          # Main orchestration file
├── modules/                            # Reusable Bicep modules
│   ├── RG.bicep                        # Resource Group
│   ├── AppService/
│   │   └── webApp.bicep
│   ├── AppServicePlans/
│   │   └── appServicePlan.bicep
│   ├── FunctionApp/
│   │   └── function-app.bicep
│   ├── Network-Interface/
│   │   └── NIC.bicep
│   ├── NSG/
│   │   └── nsg.bicep
│   ├── Public-ips/
│   │   └── publicIp.bicep
│   ├── Storage-Account/
│   │   └── StorageAcc.bicep
│   ├── Virtual-Machine/
│   │   └── vm.bicep
│   └── Virtual-Network/
│       ├── peering.bicep
│       └── vnet.bicep
├── parameters/                         # Parameter files for different scenarios
│   ├── complete-deployment.bicepparam  # All resources
│   ├── minimal-deployment.bicepparam   # RG + VNet only
│   ├── vnet-and-appservice.bicepparam  # RG + VNet + App Services
│   ├── vm-deployment.bicepparam        # RG + VNet + VMs
│   └── dev-environment.bicepparam      # Dev environment setup
└── azure-pipelines.yml                 # CI/CD pipeline

```

## Key Features

### Dynamic Resource Deployment
Deploy any combination of resources with boolean flags:
- `deployResourceGroup` - Enable/disable resource group creation
- `deployNetworking` - Enable/disable all network resources
- `deployStorage` - Enable/disable storage accounts
- `deployAppService` - Enable/disable app services
- `deployFunctionApp` - Enable/disable function apps
- `deployVirtualMachines` - Enable/disable VMs

### Network Configuration
- `VnetSpoke1Enabled`, `VnetSpoke2Enabled`, `VnetHubEnabled` - Control which virtual networks to deploy
- `enableVnetPeering` - Enable/disable network peering
- Hub-and-spoke network topology support

### Scalable Resources
- `vmCount` - Number of VMs to deploy (0-3)
- `appServiceInstanceCount` - Number of app services to deploy
- `appServicePlanSkuName` / `appServicePlanSkuTier` - App service plan tier

## Deployment Scenarios

### 1. Complete Deployment (All Resources)
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/complete-deployment.bicepparam
```
**Deploys:** RG, 3 Spoke + Hub VNets with peering, 3 VMs, NSGs, Public IPs, Storage, AppService Plan, 2 App Services, Function App

### 2. Minimal Deployment (RG + VNet Only)
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/minimal-deployment.bicepparam
```
**Deploys:** RG, Spoke1 VNet only

### 3. Manager's Requirement (RG + VNet + App Services)
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam
```
**Deploys:** RG, Spoke1 VNet, 1 App Service Plan, 2 App Services

### 4. VM Deployment (RG + VNet + VMs)
```bash
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vm-deployment.bicepparam
```
**Deploys:** RG, All 3 VNets with peering, 3 VMs with NICs and Public IPs

### 5. Development Environment
```bash
az deployment group create \
  --resource-group myproject-dev-rg \
  --template-file main.bicep \
  --parameters parameters/dev-environment.bicepparam
```
**Deploys:** RG, Spoke1 VNet, Free-tier App Service Plan, 1 App Service, Storage Account

## Custom Deployments

Override parameters at deployment time:

```bash
# Deploy with custom resource count
az deployment group create \
  --resource-group myproject-custom \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam \
  --parameters vmCount=2 appServiceInstanceCount=3 environment='custom'

# Deploy with parameter overrides
az deployment group create \
  --resource-group myproject-custom \
  --template-file main.bicep \
  --parameters projectName='MyCustomProject' \
  --parameters deployAppService=true deployVirtualMachines=false \
  --parameters location='eastus'
```

## Parameter Reference

### Global Parameters
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `location` | string | `uaenorth` | Azure region for resource deployment |
| `environment` | string | `dev` | Environment name (dev, staging, prod) |
| `projectName` | string | `MyProject` | Project prefix for resource naming |

### Deployment Flags
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `deployResourceGroup` | bool | `true` | Create resource group |
| `deployNetworking` | bool | `true` | Deploy all network resources |
| `deployStorage` | bool | `true` | Create storage account |
| `deployAppService` | bool | `true` | Deploy app services |
| `deployFunctionApp` | bool | `true` | Deploy function app |
| `deployVirtualMachines` | bool | `true` | Deploy VMs |

### Network Parameters
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `VnetSpoke1Enabled` | bool | `true` | Deploy Spoke1 VNet (10.1.0.0/16) |
| `VnetSpoke2Enabled` | bool | `true` | Deploy Spoke2 VNet (10.2.0.0/16) |
| `VnetHubEnabled` | bool | `true` | Deploy Hub VNet (10.0.0.0/16) |
| `enableVnetPeering` | bool | `true` | Enable VNet peering |

### Scalability Parameters
| Parameter | Type | Default | Description |
| vmCount` | int | `3` | Number of VMs (0-3) |
| `appServiceInstanceCount` | int | `2` | Number of app services |
| `appServicePlanSkuName` | string | `P1v2` | App service SKU |
| `appServicePlanSkuTier` | string | `PremiumV2` | App service tier |
| `storageAccountSku` | string | `Standard_LRS` | Storage account SKU |

## Azure DevOps Pipeline Integration

The `azure-pipelines.yml` provides automated deployment stages:

1. **Validate Stage** - Validates all Bicep templates
2. **Deploy to Dev** - Deploys dev environment on develop branch
3. **Deploy to Staging** - Deploys staging (RG + VNet + App Services)
4. **Deploy to Production** - Deploys all resources to production
5. **Deploy Custom** - Manual custom deployments with parameter overrides

## Outputs

After deployment, the following outputs are available:
- `storageAccountId` - Storage account resource ID
- `appServicePlanId` - App service plan resource ID
- `vnet1Id` - Spoke1 VNet resource ID
- `vnet2Id` - Spoke2 VNet resource ID
- `hubVnetId` - Hub VNet resource ID
- `vmCount` - No. of VMs deployed
- `appServiceCount` - No. of app services deployed
- `nsgId` - Network security group ID

## Quick Start Examples

### Example 1: Manager Says "Create RG + VNet + 1 Plan + 2 App Services"
```bash
# Use the vnet-and-appservice parameter file
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam
```

### Example 2: Manager Says "Create RG + VNet Only"
```bash
# Use the minimal parameter file
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/minimal-deployment.bicepparam
```

### Example 3: Manager Says "Create Everything"
```bash
# Use the complete parameter file
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/complete-deployment.bicepparam
```

### Example 4: Custom Requirement - "4 App Services instead of 2"
```bash
# Override the parameter
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam \
  --parameters appServiceInstanceCount=4
```

## Conditional Logic

The main.bicep uses Bicep conditionals (`if` expressions) to control resource creation:

```bicep
module nic './modules/Network-Interface/NIC.bicep' = if (deployNetworking && deployVirtualMachines && VnetSpoke1Enabled && vmCount >= 1) {
  // Resource only created if conditions are met
}

module appService './modules/AppService/webApp.bicep' = [
  for i in range(1, appServiceInstanceCount + 1): if (deployAppService) {
    // Creates N app services based on appServiceInstanceCount
  }
]
```

## Prerequisites

- Azure CLI with Bicep CLI extension
- Azure subscription with appropriate permissions
- PowerShell or Bash shell for running deployment commands
- (Optional) Azure DevOps for pipeline automation

## Installation & Setup

```bash
# Install Azure CLI
# https://learn.microsoft.com/en-us/cli/azure/install-azure-cli

# Login to Azure
az login

# Set default subscription
az account set --subscription <subscription-id>

# Validate your Bicep templates
az bicep build --file main.bicep

# Create resource group (if deployResourceGroup=false)
az group create --name myproject-rg --location uaenorth
```

## Best Practices

1. **Use Parameter Files** - Keep parameter files version-controlled and use them consistently
2. **Test Locally** - Validate templates before deployment with `az bicep build`
3. **Use Naming Conventions** - The projectName parameter adds consistency to all resource names
4. **Plan Capacity** - Review vmCount and appServiceInstanceCount before deploying
5. **Security** - Sensitive parameters (passwords) should be from Key Vault in production
6. **Tagging** - Consider adding tags for cost allocation and organization

## Troubleshooting

### Validation Fails
```bash
# Validate the template
az bicep build --file main.bicep

# Check for syntax errors
az deployment group validate \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/dev-environment.bicepparam
```

### NSG Not Found
The project references an existing NSG named `bicep-nsg`. Ensure it exists or create it:
```bash
az network nsg create \
  --resource-group myproject-rg \
  --name bicep-nsg
```

## Contributing

When adding new modules:
1. Create module in appropriate subdirectory under `modules/`
2. Update main.bicep with conditional logic
3. Create/update parameter files for new scenarios
4. Document changes in README

## Support

For questions or issues, refer to:
- [Bicep Documentation](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [Azure CLI Documentation](https://learn.microsoft.com/cli/azure/)
