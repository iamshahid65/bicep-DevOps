param location string = resourceGroup().location
param pipName string
param allocationMethod string = 'Static'
param skuName string = 'Standard'
param tags object = {}

resource publicIp 'Microsoft.Network/publicIPAddresses@2022-09-01' = {
  name: pipName
  location: location
  tags: tags
  sku: {
    name: skuName
  }
  properties: {
    publicIPAllocationMethod: allocationMethod
  }
}

output publicIpId string = publicIp.id
output publicIpAddress string = publicIp.properties.ipAddress
