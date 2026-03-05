// ==================== PARAMETERS ====================
param location string = 'uaenorth'
param environment string = 'dev'
param projectName string = 'MyProject'

// Resource Deployment Flags
param deployResourceGroup bool = true
param deployNetworking bool = true
param deployStorage bool = true
param deployAppService bool = true
param deployFunctionApp bool = true
param deployVirtualMachines bool = true

// Networking Configuration
param VnetSpoke1Enabled bool = true
param VnetSpoke2Enabled bool = true
param VnetHubEnabled bool = true
param enableVnetPeering bool = true

// App Service Configuration
param appServiceInstanceCount int = 2
param appServicePlanSkuName string = 'P1v2'
param appServicePlanSkuTier string = 'PremiumV2'

// VM Configuration
param vmCount int = 3

// Storage Configuration
param storageAccountName string = 'st${uniqueString(az.resourceGroup().id)}'
param storageAccountSku string = 'Standard_LRS'

// ==================== EXISTING RESOURCES ====================
resource nsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' existing = {
  name: 'bicep-nsg'
}

output nsgId string = nsg.id

// ==================== RESOURCE GROUP ====================
module resourceGroup './modules/RG.bicep' = if (deployResourceGroup) {
  scope: subscription()
  params: {
    location: location
    resourceGroupName: '${projectName}-${environment}-rg'
  }
}

// ==================== NETWORKING ====================
// Spoke 1 Virtual Network
module virtualNetwork './modules/Virtual-Network/vnet.bicep' = if (deployNetworking && VnetSpoke1Enabled) {
  params: {
    location: location
    vnetName: '${projectName}-Spoke1-Vnet'
    addressSpace: '10.1.0.0/16'
    subnets: [
      {
        name: 'Spoke1Subnet1'
        properties: {
          addressPrefix: '10.1.1.0/24'
        }
      }
      {
        name: 'Spoke1Subnet2'
        properties: {
          addressPrefix: '10.1.2.0/24'
        }
      }
    ]
  }
}

// Spoke 2 Virtual Network
module virtualNetwork2 './modules/Virtual-Network/vnet.bicep' = if (deployNetworking && VnetSpoke2Enabled) {
  params: {
    location: location
    vnetName: '${projectName}-Spoke2-Vnet'
    addressSpace: '10.2.0.0/16'
    subnets: [
      {
        name: 'Spoke2Subnet1'
        properties: {
          addressPrefix: '10.2.1.0/24'
        }
      }
      {
        name: 'Spoke2Subnet2'
        properties: {
          addressPrefix: '10.2.2.0/24'
        }
      }
    ]
  }
}

// Hub Virtual Network
module hubVirtualNetwork './modules/Virtual-Network/vnet.bicep' = if (deployNetworking && VnetHubEnabled) {
  params: {
    location: location
    vnetName: '${projectName}-Hub-Vnet'
    addressSpace: '10.0.0.0/16'
    subnets: [
      {
        name: 'HubSubnet1'
        properties: {
          addressPrefix: '10.0.10.0/24'
        }
      }
    ]
  }
}

// Public IPs
module publicIp './modules/Public-ips/publicIp.bicep' = if (deployNetworking && deployVirtualMachines && vmCount >= 1) {
  params: {
    location: location
    pipName: '${projectName}-PublicIp1'
  }
}

module publicIp2 './modules/Public-ips/publicIp.bicep' = if (deployNetworking && deployVirtualMachines && vmCount >= 2) {
  params: {
    location: location
    pipName: '${projectName}-PublicIp2'
  }
}

module publicIp3 './modules/Public-ips/publicIp.bicep' = if (deployNetworking && deployVirtualMachines && vmCount >= 3) {
  params: {
    location: location
    pipName: '${projectName}-PublicIp3'
  }
}

// Network Interfaces
module nic './modules/Network-Interface/NIC.bicep' = if (deployNetworking && deployVirtualMachines && VnetSpoke1Enabled && vmCount >= 1) {
  params: {
    location: location
    nicName: '${projectName}-myNic1'
    subnetId: virtualNetwork.outputs.subnetMap['Spoke1Subnet1']
    publicIpId: publicIp.outputs.publicIpId
    nsgId: nsg.id
  }
}
module nic2 './modules/Network-Interface/NIC.bicep' = if (deployNetworking && deployVirtualMachines && VnetSpoke2Enabled && vmCount >= 2) {
  params: {
    location: location
    nicName: '${projectName}-myNic2'
    subnetId: virtualNetwork2.outputs.subnetMap['Spoke2Subnet1']
    publicIpId: publicIp2.outputs.publicIpId
    nsgId: nsg.id
  }
}

module nic3 './modules/Network-Interface/NIC.bicep' = if (deployNetworking && deployVirtualMachines && VnetHubEnabled && vmCount >= 3) {
  params: {
    location: location
    nicName: '${projectName}-myNic3'
    subnetId: hubVirtualNetwork.outputs.subnetMap['HubSubnet1']
    publicIpId: publicIp3.outputs.publicIpId
    nsgId: nsg.id
  }
}

// Network Peering
module hubToSpoke1Peering './modules/Virtual-Network/peering.bicep' = if (deployNetworking && enableVnetPeering && VnetHubEnabled && VnetSpoke1Enabled) {
  params: {
    sourceVnetName: hubVirtualNetwork.outputs.vnetName
    remoteVnetId: virtualNetwork.outputs.vnetId
    peeringName: 'Hub-to-Spoke1'
    allowForwardedTraffic: true
    allowGatewayTransit: true
    allowVirtualNetworkAccess: true
    useRemoteGateways: false
  }
}

module spoke1ToHubPeering './modules/Virtual-Network/peering.bicep' = if (deployNetworking && enableVnetPeering && VnetHubEnabled && VnetSpoke1Enabled) {
  params: {
    sourceVnetName: virtualNetwork.outputs.vnetName
    remoteVnetId: hubVirtualNetwork.outputs.vnetId
    peeringName: 'Spoke1-to-Hub'
    allowForwardedTraffic: true
    allowGatewayTransit: true
    allowVirtualNetworkAccess: true
    useRemoteGateways: false
  }
}

module hubToSpoke2Peering './modules/Virtual-Network/peering.bicep' = if (deployNetworking && enableVnetPeering && VnetHubEnabled && VnetSpoke2Enabled) {
  params: {
    sourceVnetName: hubVirtualNetwork.outputs.vnetName
    remoteVnetId: virtualNetwork2.outputs.vnetId
    peeringName: 'Hub-to-Spoke2'
    allowForwardedTraffic: true
    allowGatewayTransit: true
    allowVirtualNetworkAccess: true
    useRemoteGateways: false
  }
}

module spoke2ToHubPeering './modules/Virtual-Network/peering.bicep' = if (deployNetworking && enableVnetPeering && VnetHubEnabled && VnetSpoke2Enabled) {
  params: {
    sourceVnetName: virtualNetwork2.outputs.vnetName
    remoteVnetId: hubVirtualNetwork.outputs.vnetId
    peeringName: 'Spoke2-to-Hub'
    allowForwardedTraffic: true
    allowGatewayTransit: true
    allowVirtualNetworkAccess: true
    useRemoteGateways: false
  }
}
// ==================== VIRTUAL MACHINES ====================
module virtualMachine './modules/Virtual-Machine/vm.bicep' = if (deployVirtualMachines && vmCount >= 1) {
  params: {
    location: location
    vmName: '${projectName}-VM1'
    adminUsername: 'vmadmin'
    adminPassword: 'Admin6565@@'
    nicId: nic.outputs.nicId
  }
}

module virtualMachine2 './modules/Virtual-Machine/vm.bicep' = if (deployVirtualMachines && vmCount >= 2) {
  params: {
    location: location
    vmName: '${projectName}-VM2'
    adminUsername: 'vmadmin'
    adminPassword: 'Admin6565@@'
    nicId: nic2.outputs.nicId
  }
}

module virtualMachine3 './modules/Virtual-Machine/vm.bicep' = if (deployVirtualMachines && vmCount >= 3) {
  params: {
    location: location
    vmName: '${projectName}-VM3'
    adminUsername: 'vmadmin'
    adminPassword: 'Admin6565@@'
    nicId: nic3.outputs.nicId
  }
}

// ==================== STORAGE & APP SERVICES ====================
module storageAccount './modules/Storage-Account/StorageAcc.bicep' = if (deployStorage) {
  params: {
    name: storageAccountName
    location: location
    sku: storageAccountSku
    disableBlobPublicAccess: true
  }
}

module AppServicePlan './modules/AppServicePlans/appServicePlan.bicep' = if (deployAppService) {
  params: {
    location: location
    appServicePlanName: '${projectName}-AppServicePlan'
    skuName: appServicePlanSkuName
    skuTier: appServicePlanSkuTier
    isLinux: true
  }
}

module azfunctionApp './modules/FunctionApp/function-app.bicep' = if (deployFunctionApp && deployStorage) {
  params: {
    name: '${projectName}-FunctionApp'
    location: location
    PlanId: AppServicePlan.outputs.planId
    StorageAccountId: storageAccount.outputs.storageAccountId
    runtime: 'python'
    extensionVersion: '~4'
    isLinux: true
    publicNetworkAccess: 'Disabled'
  }
}

module appService './modules/AppService/webApp.bicep' = [
  for i in range(1, appServiceInstanceCount + 1): if (deployAppService) {
    params: {
      location: location
      webAppName: '${projectName}-WebApp${i}'
      appServicePlanId: AppServicePlan.outputs.planId
      runtime: 'PYTHON|3.9'
    }
  }
]

// ==================== OUTPUTS ====================
output storageAccountId string = deployStorage ? storageAccount.outputs.storageAccountId : ''
output appServicePlanId string = deployAppService ? AppServicePlan.outputs.planId : ''
output vnet1Id string = VnetSpoke1Enabled ? virtualNetwork.outputs.vnetId : ''
output vnet2Id string = VnetSpoke2Enabled ? virtualNetwork2.outputs.vnetId : ''
output hubVnetId string = VnetHubEnabled ? hubVirtualNetwork.outputs.vnetId : ''
output vmCount int = vmCount
output appServiceCount int = appServiceInstanceCount
