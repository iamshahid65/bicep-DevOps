using '../main.bicep'

param location = 'uaenorth'
param environment = 'dev'
param projectName = 'MyProject'

// Deploy only RG and VNet
param deployResourceGroup = true
param deployNetworking = true
param deployStorage = false
param deployAppService = false
param deployFunctionApp = false
param deployVirtualMachines = false

// Networking configuration
param VnetSpoke1Enabled = true
param VnetSpoke2Enabled = false
param VnetHubEnabled = false
param enableVnetPeering = false

// App Service configuration
param appServiceInstanceCount = 0
param appServicePlanSkuName = 'F1'
param appServicePlanSkuTier = 'Free'

// VM configuration
param vmCount = 0

// Storage configuration
param storageAccountSku = 'Standard_LRS'
