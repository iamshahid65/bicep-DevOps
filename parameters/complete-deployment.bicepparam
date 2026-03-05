using '../main.bicep'

param location = 'uaenorth'
param environment = 'prod'
param projectName = 'MyProject'

// Deploy all resources
param deployResourceGroup = true
param deployNetworking = true
param deployStorage = true
param deployAppService = true
param deployFunctionApp = true
param deployVirtualMachines = true

// Networking configuration
param VnetSpoke1Enabled = true
param VnetSpoke2Enabled = true
param VnetHubEnabled = true
param enableVnetPeering = true

// App Service configuration
param appServiceInstanceCount = 2
param appServicePlanSkuName = 'P1v2'
param appServicePlanSkuTier = 'PremiumV2'

// VM configuration
param vmCount = 3

// Storage configuration
param storageAccountSku = 'Standard_LRS'
