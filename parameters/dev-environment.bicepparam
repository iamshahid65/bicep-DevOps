using '../main.bicep'

param location = 'uaenorth'
param environment = 'dev'
param projectName = 'MyProject-Dev'

// Minimal deployment for development
param deployResourceGroup = true
param deployNetworking = true
param deployStorage = true
param deployAppService = true
param deployFunctionApp = false
param deployVirtualMachines = false

// Networking configuration
param VnetSpoke1Enabled = true
param VnetSpoke2Enabled = false
param VnetHubEnabled = false
param enableVnetPeering = false

// App Service configuration - single app service plan with 1 app
param appServiceInstanceCount = 1
param appServicePlanSkuName = 'F1'
param appServicePlanSkuTier = 'Free'

// VM configuration
param vmCount = 0

// Storage configuration
param storageAccountSku = 'Standard_LRS'
