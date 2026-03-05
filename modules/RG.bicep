targetScope = 'subscription'
param location string = 'eastus'
param resourceGroupName string = 'myResourceGroup'
resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: resourceGroupName
  location: location
}
output resourceGroupId string = rg.id
output resourceGroupName string = rg.name
