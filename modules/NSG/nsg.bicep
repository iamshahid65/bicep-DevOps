param location string = resourceGroup().location
param nsgName string
param tags object = {}
resource networksecurityGroup 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: nsgName
  location: location
  tags: tags
}
output nsgId string = networksecurityGroup.id
