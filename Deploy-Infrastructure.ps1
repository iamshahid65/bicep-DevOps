# Deploy-Infrastructure.ps1
# PowerShell script to simplify Bicep deployments for easy manager interaction

param(
    [ValidateSet("minimal", "vnet-app", "vms", "complete", "dev", "custom")]
    [string]$DeploymentType = "vnet-app",
    
    [string]$ResourceGroup = "myproject-rg",
    [string]$Location = "uaenorth",
    [string]$Environment = "dev",
    [string]$ProjectName = "MyProject",
    [int]$AppServiceCount = 2,
    [int]$VMCount = 3,
    [string]$AppServiceSku = "P1v2",
    [switch]$ValidateOnly = $false
)

# Color output
$SuccessColor = 'Green'
$ErrorColor = 'Red'
$WarningColor = 'Yellow'
$InfoColor = 'Cyan'

function Write-Success {
    param([string]$Message)
    Write-Host "[✓] $Message" -ForegroundColor $SuccessColor
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "[✗] $Message" -ForegroundColor $ErrorColor
}

function Write-Info {
    param([string]$Message)
    Write-Host "[ℹ] $Message" -ForegroundColor $InfoColor
}

function Write-Warning-Custom {
    param([string]$Message)
    Write-Host "[⚠] $Message" -ForegroundColor $WarningColor
}

# Main script
Write-Info "=========================================="
Write-Info "  Bicep Infrastructure Deployment Tool"
Write-Info "=========================================="
Write-Host ""

# Check prerequisites
Write-Info "Checking prerequisites..."

# Check Azure CLI
try {
    $azVersion = az --version | Select-Object -First 1
    Write-Success "Azure CLI installed: $azVersion"
} catch {
    Write-Error-Custom "Azure CLI not found. Please install: https://learn.microsoft.com/cli/azure/install-azure-cli"
    exit 1
}

# Check if logged in
try {
    $currentAccount = az account show --query 'name' -o tsv
    Write-Success "Logged in as: $currentAccount"
} catch {
    Write-Warning-Custom "Not authenticated. Logging in..."
    az login
}

Write-Host ""
Write-Info "Deployment Configuration:"
Write-Host "  Deployment Type: $DeploymentType"
Write-Host "  Resource Group: $ResourceGroup"
Write-Host "  Location: $Location"
Write-Host "  Environment: $Environment"
Write-Host "  Project Name: $ProjectName"
Write-Host "  App Services: $AppServiceCount"
Write-Host "  VMs: $VMCount"
Write-Host "  App Service SKU: $AppServiceSku"
Write-Host ""

# Determine parameters file
$parameterFile = switch ($DeploymentType) {
    "minimal" { "parameters/minimal-deployment.bicepparam" }
    "vnet-app" { "parameters/vnet-and-appservice.bicepparam" }
    "vms" { "parameters/vm-deployment.bicepparam" }
    "complete" { "parameters/complete-deployment.bicepparam" }
    "dev" { "parameters/dev-environment.bicepparam" }
    "custom" { $null }
    default { "parameters/vnet-and-appservice.bicepparam" }
}

if ($null -ne $parameterFile) {
    Write-Info "Using parameter file: $parameterFile"
} else {
    Write-Info "Using custom parameters..."
}

Write-Host ""

# Create resource group if it doesn't exist
Write-Info "Ensuring resource group exists: $ResourceGroup"
az group create --name $ResourceGroup --location $Location | Out-Null

if ($LASTEXITCODE -eq 0) {
    Write-Success "Resource group '$ResourceGroup' is ready"
} else {
    Write-Error-Custom "Failed to create/verify resource group"
    exit 1
}

# Validate template
Write-Info "Validating Bicep template..."

$validationCmd = @(
    "az deployment group validate",
    "--resource-group $ResourceGroup",
    "--template-file main.bicep"
)

if ($null -ne $parameterFile) {
    $validationCmd += "--parameters $parameterFile"
}

$validationCmd += "--parameters projectName='$ProjectName' environment='$Environment' location='$Location'"
$validationCmd += "--parameters appServiceInstanceCount=$AppServiceCount vmCount=$VMCount appServicePlanSkuName='$AppServiceSku'"

$validationCmd = $validationCmd -join " "

Write-Info "Running: $validationCmd`n"
Invoke-Expression $validationCmd

if ($LASTEXITCODE -ne 0) {
    Write-Error-Custom "Template validation failed!"
    exit 1
} else {
    Write-Success "Template validation passed!"
}

if ($ValidateOnly) {
    Write-Success "Validation complete. No deployment executed (ValidateOnly flag set)."
    exit 0
}

Write-Host ""
Write-Warning-Custom "This will deploy resources and may incur Azure costs."

$confirmation = Read-Host "Continue with deployment? (yes/no)"

if ($confirmation -ne "yes") {
    Write-Info "Deployment cancelled."
    exit 0
}

# Deploy
Write-Host ""
Write-Info "Deploying infrastructure..."

$deploymentCmd = @(
    "az deployment group create",
    "--resource-group $ResourceGroup",
    "--template-file main.bicep"
)

if ($null -ne $parameterFile) {
    $deploymentCmd += "--parameters $parameterFile"
}

$deploymentCmd += "--parameters projectName='$ProjectName' environment='$Environment' location='$Location'"
$deploymentCmd += "--parameters appServiceInstanceCount=$AppServiceCount vmCount=$VMCount appServicePlanSkuName='$AppServiceSku'"

$deploymentCmd = $deploymentCmd -join " "

Write-Info "Running deployment..."
Invoke-Expression $deploymentCmd

if ($LASTEXITCODE -eq 0) {
    Write-Success "Deployment completed successfully!"
    
    Write-Host ""
    Write-Info "Retrieving outputs..."
    $outputs = az deployment group show --resource-group $ResourceGroup --query 'properties.outputs' -o json | ConvertFrom-Json
    
    if ($outputs) {
        Write-Host ""
        Write-Info "Deployment Outputs:"
        foreach ($output in $outputs.PSObject.Properties) {
            Write-Host "  $($output.Name): $($output.Value.value)"
        }
    }
    
    Write-Host ""
    Write-Success "✓ Infrastructure deployment complete!"
    
} else {
    Write-Error-Custom "Deployment failed!"
    exit 1
}
