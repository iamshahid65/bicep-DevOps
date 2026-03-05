param sourceVnetName string
param remoteVnetId string
param peeringName string
param allowForwardedTraffic bool = true
param allowGatewayTransit bool = false
param useRemoteGateways bool = false
param allowVirtualNetworkAccess bool = true

resource sourceVnet 'Microsoft.Network/virtualNetworks@2023-04-01' existing = {
  name: sourceVnetName
}

resource peering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  parent: sourceVnet
  name: peeringName
  properties: {
    remoteVirtualNetwork: {
      id: remoteVnetId
    }
    allowForwardedTraffic: allowForwardedTraffic
    allowGatewayTransit: allowGatewayTransit
    useRemoteGateways: useRemoteGateways
    allowVirtualNetworkAccess: allowVirtualNetworkAccess
  }
}

output peeringId string = peering.id
