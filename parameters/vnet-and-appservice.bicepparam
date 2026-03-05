using '../main.bicep'

param location = 'uaenorth'
param environment = 'staging'
param projectName = 'MyProject'

// Deploy RG, VNet, and App Services (Manager's requirement)
param deployResourceGroup = true
param deployNetworking = true
param deployStorage = false
param deployAppService = true
param deployFunctionApp = false
param deployVirtualMachines = false

// Networking configuration
param VnetSpoke1Enabled = true
param VnetSpoke2Enabled = false
param VnetHubEnabled = false
param enableVnetPeering = false

// App Service configuration - 1 plan and 2 app services
param appServiceInstanceCount = 2
param appServicePlanSkuName = 'P1v2'
param appServicePlanSkuTier = 'PremiumV2'

// VM configuration
param vmCount = 0

// Storage configuration
param storageAccountSku = 'Standard_LRS'
