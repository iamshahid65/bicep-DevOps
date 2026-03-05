@description('Function App Name')
param name string
@description('Location for all resources.')
param location string = resourceGroup().location
@description('App Service plan resource id (from function-plan module)')
param PlanId string
@description('Storage Account resource id (from storage-account module)')
@secure()
param StorageAccountId string
@description('Worker runtime: dotnet | node | python | java | powershell | custom')
@allowed([
  'dotnet'
  'node'
  'python'
  'java'
  'powershell'
  'custom'
])
param runtime string='python'
@description('Functions host version')
param extensionVersion  string = '~4'
@description('Linux (true) or Windows (false)')
param isLinux bool = false
@description('Disable public access? (Enabled|Disabled)')
@allowed([  'Enabled','Disabled'])
param publicNetworkAccess  string = 'Disabled'
@description('OPTIONAL: Subnet id for Regional VNet Integration (delegated to Microsoft.Web/serverFarms). Leave empty to skip.')
param virtualNetworkSubnetId   string = ''

resource functionApp 'Microsoft.Web/sites@2023-12-01' = {
  name: name
  location: location
  properties: {
    serverFarmId: PlanId
    siteConfig: {
      appSettings: [
        {
          name: 'AzureWebJobsStorage'
          value: StorageAccountId
        }
        {
          name: 'FUNCTIONS_WORKER_RUNTIME'
          value: runtime
        }
        {
          name: 'FUNCTIONS_EXTENSION_VERSION'
          value: extensionVersion
        }
      ]
      linuxFxVersion: isLinux ? 'DOCKER|mcr.microsoft.com/azure-functions/dotnet-isolated:4' : ''
      publicNetworkAccess: publicNetworkAccess
    }
    virtualNetworkSubnetId: virtualNetworkSubnetId != '' ? virtualNetworkSubnetId : null
  }
}
output functionAppId string = functionApp.id
