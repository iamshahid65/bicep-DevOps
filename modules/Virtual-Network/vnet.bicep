param location string = 'uaenorth'
param vnetName string = 'Bicep-Vnet'
param addressSpace string = '10.0.0.0/16'
param subnets array = []

// VNET
resource vnet 'Microsoft.Network/virtualNetworks@2023-04-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        addressSpace
      ]
    }
  }
}

// SUBNETS
resource subnet 'Microsoft.Network/virtualNetworks/subnets@2023-04-01' = [
  for (subnetItem, index) in subnets: {
    name: subnetItem.name
    parent: vnet
    properties: {
      addressPrefix: subnetItem.properties.addressPrefix
    }
  }
]

// ✅ Step 1: Create array of key-value pairs
var subnetArray = [
  for (subnetItem, index) in subnets: {
    key: subnetItem.name
    value: subnet[index].id
  }
]

// ✅ Step 2: Convert array → object
var subnetMapVar = reduce(
  subnetArray,
  {},
  (current, item) => union(current, {
    '${item.key}': item.value
  })
)

// Outputs
output subnetMap object = subnetMapVar
output vnetId string = vnet.id
output vnetName string = vnet.name

