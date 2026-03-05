# Troubleshooting Guide

## Common Issues & Solutions

---

## 🔴 Azure CLI Issues

### Issue: "az command not found"
**Root Cause:** Azure CLI not installed  
**Solution:**
```bash
# Install Azure CLI
# Windows: https://aka.ms/azcli
# Or use: winget install Microsoft.AzureCLI

# Verify installation
az --version
```

### Issue: "Not authenticated" or access denied
**Root Cause:** Not logged into Azure  
**Solution:**
```bash
# Interactive login (opens browser)
az login

# Verify account
az account show

# List available subscriptions
az account list --output table

# Select specific subscription
az account set --subscription <subscription-id>
```

### Issue: "Insufficient permissions" or "Forbidden"
**Root Cause:** User doesn't have required Azure role  
**Solution:**
1. Ask admin to assign **Contributor** role to your account
2. Verify your permissions:
   ```bash
   az role assignment list --assignee <your-email>
   ```

---

## 🔴 Template/Parameter Issues

### Issue: "Template validation failed"
**Root Cause:** Bicep syntax error  
**Solution:**
```bash
# Build and validate Bicep
az bicep build --file main.bicep

# This shows detailed syntax errors
az deployment group validate \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/minimal-deployment.bicepparam

# Review error messages - look for line numbers
```

### Issue: "Could not find module"
**Root Cause:** Wrong path in module reference  
**Solution:**
```
✓ Correct: './modules/Virtual-Network/vnet.bicep'
✗ Wrong:   './modules/Virtual-Network/'
✗ Wrong:   'Virtual-Network/vnet.bicep'
✗ Wrong:   './Virtual-Network/vnet.bicep'
```

### Issue: "Parameter file not found"
**Root Cause:** Wrong path or missing parameters directory  
**Solution:**
```bash
# Check file exists
ls parameters/vnet-and-appservice.bicepparam  # Unix/Mac
dir parameters\vnet-and-appservice.bicepparam  # Windows

# Use correct path (from project root)
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam
```

### Issue: "BCP036: Invalid resource type"
**Root Cause:** Resource API version is outdated or typo in resource type  
**Solution:**
```bicep
# Check correct resource type syntax:
resource vm 'Microsoft.Compute/virtualMachines@2022-03-01' = {
  //                                              ^^ API version
}
```

---

## 🔴 Deployment Issues

### Issue: "Network security group 'bicep-nsg' not found"
**Root Cause:** NSG doesn't exist in resource group  
**Solution:**
```bash
# Create the NSG
az network nsg create \
  --resource-group myproject-rg \
  --name bicep-nsg

# Verify it exists
az network nsg show \
  --resource-group myproject-rg \
  --name bicep-nsg
```

### Issue: Deployment stuck or timeout
**Root Cause:** Resource taking too long to create  
**Solution:**
```bash
# Check deployment status
az deployment group show \
  --resource-group myproject-rg \
  --name <deployment-name> \
  --query properties.provisioningState

# Expected states:
# - "Accepted" - Validation done, creating
# - "Running" - In progress
# - "Succeeded" - Done!
# - "Failed" - Error occurred

# Get detailed error
az deployment group show \
  --resource-group myproject-rg \
  --name <deployment-name> \
  --query properties.error
```

### Issue: "Quota exceeded" error
**Root Cause:** Subscription limit reached  
**Solution:**
```bash
# Check current usage
az compute vm list --query "length(@)" # Count VMs
az appservice plan list --query "length(@)" # Count app plans

# View subscription limits
# Go to: https://portal.azure.com
# Settings > Subscriptions > Usage + quotas
```

### Issue: "Resource already exists"
**Root Cause:** Trying to create duplicate resource  
**Solution:**
```bash
# Option 1: Use different resource group
az group create --name myproject-rg2 --location uaenorth

# Option 2: Use different projectName parameter
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters projectName='DifferentName'

# Option 3: Delete and redeploy
az group delete --name myproject-rg --yes
```

---

## 🔴 File & Script Issues

### Issue: PowerShell script execution policy error
**Root Cause:** Execution policy prevents script running  
**Solution:**
```powershell
# View current policy
Get-ExecutionPolicy

# Set to allow local scripts (CurrentUser only)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Then run script
.\Deploy-Infrastructure.ps1 -DeploymentType vnet-app
```

### Issue: Batch script "command not recognized"
**Root Cause:** Running with wrong shell or path issues  
**Solution:**
```bash
# Run from Command Prompt (not PowerShell)
cd d:\Bicep-Scripts\Modular-Approach
Deploy-Infrastructure.bat vnet-app

# Or full path
"d:\Bicep-Scripts\Modular-Approach\Deploy-Infrastructure.bat" vnet-app
```

---

## 🔴 Parameter Issues

### Issue: Parameter doesn't seem to work
**Root Cause:** Parameter syntax error or typo  
**Solution:**
```bash
# ✓ Correct syntax
--parameters vmCount=3

# ✓ With quotes (for string values)
--parameters projectName='MyProject'

# ✓ Multiple parameters
--parameters vmCount=3 appServiceInstanceCount=2

# ✗ Wrong
--parameters vmCount : 3
--parameters vmCount = 3
--parameters --vmCount 3
```

### Issue: "vmCount parameter not recognized"
**Root Cause:** Parameter not defined in template  
**Solution:**
```bash
# Check main.bicep has the parameter
grep "param vmCount" main.bicep

# Usage should be:
--parameters vmCount=2
```

---

## 🔴 Output & Results Issues

### Issue: "Cannot retrieve deployment outputs"
**Root Cause:** Deployment failed or outputs weren't created  
**Solution:**
```bash
# Check deployment status first
az deployment group show \
  --resource-group myproject-rg \
  --query properties.provisioningState

# If Succeeded, get outputs
az deployment group show \
  --resource-group myproject-rg \
  --query properties.outputs \
  --output json
```

### Issue: "Resource group not found"
**Root Cause:** Resource group doesn't exist or wrong name  
**Solution:**
```bash
# List resource groups
az group list --output table

# Create one if needed
az group create \
  --name myproject-rg \
  --location uaenorth
```

---

## 📊 Deployment Status Checks

### Check current deployment status
```bash
# Summary
az deployment group show \
  --resource-group myproject-rg \
  --query properties.provisioningState \
  --output tsv

# Detailed
az deployment group show \
  --resource-group myproject-rg \
  --output json | jq .properties
```

### Monitor deployment in progress
```bash
# Real-time monitoring (on Windows with Az CLI v2.25+)
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam \
  --no-wait  # Returns immediately

# Later, check status
az deployment group show \
  --resource-group myproject-rg \
  --name <name-from-previous-output>
```

---

## 🛠️ Debugging Techniques

### Enable verbose output
```bash
# Add -vv or -vvv for more details
az deployment group create \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam \
  --verbose
```

### Test template without deployment
```bash
# Validates syntax and configuration
az deployment group validate \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam

# Shows all errors/warnings without creating resources
```

### Generate what-if preview
```bash
# See what would be created/changed
az deployment group what-if \
  --resource-group myproject-rg \
  --template-file main.bicep \
  --parameters parameters/vnet-and-appservice.bicepparam
```

---

## 🔐 Security Issues

### Issue: Credentials exposed in logs
**Root Cause:** Password visible in console  
**Solution:**
```bicep
# In production, use Key Vault reference:
param adminPassword string = 'Admin6565@@'  // ✗ Bad - hardcoded

# Instead:
param adminPassword string @secure()  // ✓ Good - requires input
```

### Issue: Public access enabled when shouldn't be
**Root Cause:** Default settings  
**Verify:**
```bash
# Check storage account blob access
az storage account show \
  --resource-group myproject-rg \
  --name <storageaccountname> \
  --query properties.allowBlobPublicAccess

# Our template sets: disableBlobPublicAccess = true ✓
```

---

## 📋 Verification Checklist

Before asking for help, verify:

- [ ] `az --version` returns a version (not command not found)
- [ ] `az account show` works (you're authenticated)
- [ ] Resource group exists: `az group show --name myproject-rg`
- [ ] NSG exists: `az network nsg show --resource-group myproject-rg --name bicep-nsg`
- [ ] Template builds: `az bicep build --file main.bicep`
- [ ] Parameters file exists: `ls parameters/vnet-and-appservice.bicepparam`
- [ ] Correct path (run from: `d:\Bicep-Scripts\Modular-Approach`)

---

## 🆘 If All Else Fails

### Get diagnostic information
```bash
# Export deployment for analysis
az deployment group show \
  --resource-group myproject-rg \
  --output json > deployment-info.json

# Check what was created
az resource list \
  --resource-group myproject-rg \
  --output table

# View recent Azure operations
az monitor activity-log list \
  --resource-group myproject-rg \
  --max-events 20
```

### Reset and start fresh
```bash
# ⚠️ WARNING: This deletes everything!
az group delete \
  --name myproject-rg \
  --yes

# Create fresh resource group
az group create \
  --name myproject-rg \
  --location uaenorth

# Try deployment again
```

---

## 📞 Getting Help

If you need more help:

1. **Check the docs:**
   - `QUICK_START.md` - Quick answers
   - `README.md` - Complete reference
   - `DEPLOYMENT-SCENARIOS.md` - Resource details

2. **Validate your setup:**
   ```bash
   az bicep build --file main.bicep
   ```

3. **Get detailed error:**
   ```bash
   az deployment group validate \
     --resource-group myproject-rg \
     --template-file main.bicep \
     --parameters parameters/vnet-and-appservice.bicepparam
   ```

4. **Contact support** with:
   - Exact error message
   - Command you ran
   - Output from `az account show`
   - Deployment status JSON

---

## 🎓 Learning Resources

- [Bicep Documentation](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [Azure CLI Reference](https://learn.microsoft.com/cli/azure/)
- [Azure Resource Templates](https://learn.microsoft.com/azure/azure-resource-manager/templates/)
- [Bicep Best Practices](https://learn.microsoft.com/azure/azure-resource-manager/bicep/best-practices)

