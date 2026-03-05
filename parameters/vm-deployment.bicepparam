using '../main.bicep'

param location = 'uaenorth'
param environment = 'prod'
param projectName = 'MyProject'

// Deploy RG, Networking, and VMs
param deployResourceGroup = true
param deployNetworking = true
param deployStorage = false
param deployAppService = false
param deployFunctionApp = false
param deployVirtualMachines = true

// Networking configuration - all vnets with peering
param VnetSpoke1Enabled = true
param VnetSpoke2Enabled = true
param VnetHubEnabled = true
param enableVnetPeering = true

// App Service configuration
param appServiceInstanceCount = 0
param appServicePlanSkuName = 'F1'
param appServicePlanSkuTier = 'Free'

// VM configuration - deploy 3 VMs
param vmCount = 3

// Storage configuration
param storageAccountSku = 'Standard_LRS'
