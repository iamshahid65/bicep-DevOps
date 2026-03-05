@description('Storage account name (globally unique, 3-24 lower-case letters and numbers).')
param name string
@description('Location for Storage Account.')
param location string = resourceGroup().location
@description('Storage account SKU. Default is Standard_LRS.')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_RAGRS'
  'Standard_ZRS'
  'Premium_LRS'
])
param sku string = 'Standard_LRS'
@description('Set true to disable anonymous blob access.')
param disableBlobPublicAccess bool = true

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-09-01' = {
  name: name
  location: location
  sku: {
    name: sku
  }
  properties: {
    allowBlobPublicAccess: !disableBlobPublicAccess
  }
}
output storageAccountId string = storageAccount.id
output storageAccountName string = storageAccount.name
