param location string
param appServicePlanName string
param skuName string
param skuTier string
param isLinux bool
resource appServicePlan 'Microsoft.Web/serverfarms@2021-02-01' = {
  name: appServicePlanName
  location: location
  sku: {
    name: skuName
    tier: skuTier
  }
  kind: isLinux ? 'linux' : 'app'
  properties: {
    reserved: isLinux
  }
}

output planId string = appServicePlan.id
output planName string = appServicePlan.name
