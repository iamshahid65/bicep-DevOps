@echo off
REM Deploy-Infrastructure.bat - Simple batch script for quick deployments

echo.
echo ========================================
echo    Bicep Infrastructure Deployment
echo ========================================
echo.

REM Check if deployment type is provided
if "%1"=="" (
    echo Usage: Deploy-Infrastructure.bat [deployment-type] [options]
    echo.
    echo Deployment Types:
    echo   minimal     - RG + VNet only
    echo   vnet-app    - RG + VNet + 1 Plan + 2 App Services (default)
    echo   vms         - RG + All VNets + 3 VMs
    echo   complete    - All resources
    echo   dev         - Development environment
    echo   custom      - Custom parameters
    echo.
    echo Examples:
    echo   Deploy-Infrastructure.bat vnet-app
    echo   Deploy-Infrastructure.bat vms
    echo   Deploy-Infrastructure.bat minimal
    echo.
    exit /b 1
)

set DEPLOYMENT_TYPE=%1
set RESOURCE_GROUP=myproject-rg
set LOCATION=uaenorth
set PROJECT_NAME=MyProject
set PARAM_FILE=

echo [*] Deployment Type: %DEPLOYMENT_TYPE%
echo [*] Resource Group: %RESOURCE_GROUP%
echo [*] Location: %LOCATION%
echo.

REM Determine parameter file
if "%DEPLOYMENT_TYPE%"=="minimal" (
    set PARAM_FILE=parameters/minimal-deployment.bicepparam
    echo [*] Using: Minimal deployment (RG + VNet)
)

if "%DEPLOYMENT_TYPE%"=="vnet-app" (
    set PARAM_FILE=parameters/vnet-and-appservice.bicepparam
    echo [*] Using: RG + VNet + App Services
)

if "%DEPLOYMENT_TYPE%"=="vms" (
    set PARAM_FILE=parameters/vm-deployment.bicepparam
    echo [*] Using: RG + VNets + VMs deployment
)

if "%DEPLOYMENT_TYPE%"=="complete" (
    set PARAM_FILE=parameters/complete-deployment.bicepparam
    echo [*] Using: Complete deployment (all resources)
)

if "%DEPLOYMENT_TYPE%"=="dev" (
    set PARAM_FILE=parameters/dev-environment.bicepparam
    echo [*] Using: Development environment
)

if "%DEPLOYMENT_TYPE%"=="custom" (
    echo [*] Using: Custom parameters
    set PARAM_FILE=
)

echo.

REM Check Azure CLI
echo [*] Checking Azure CLI...
az --version >nul 2>&1
if errorlevel 1 (
    echo [X] Azure CLI not installed. Please install: https://learn.microsoft.com/cli/azure/install-azure-cli
    exit /b 1
)
echo [OK] Azure CLI found

REM Check if logged in
echo [*] Checking Azure login...
az account show >nul 2>&1
if errorlevel 1 (
    echo [!] Not logged in. Running az login...
    call az login
    if errorlevel 1 (
        echo [X] Login failed
        exit /b 1
    )
)
echo [OK] Authenticated

echo.
echo [*] Creating resource group: %RESOURCE_GROUP%
call az group create --name %RESOURCE_GROUP% --location %LOCATION% >nul 2>&1

if errorlevel 1 (
    echo [X] Failed to create resource group
    exit /b 1
)
echo [OK] Resource group ready

echo.
echo [*] Validating Bicep template...

if not "%PARAM_FILE%"=="" (
    call az deployment group validate ^
        --resource-group %RESOURCE_GROUP% ^
        --template-file main.bicep ^
        --parameters %PARAM_FILE% ^
        --parameters projectName=%PROJECT_NAME%
) else (
    call az deployment group validate ^
        --resource-group %RESOURCE_GROUP% ^
        --template-file main.bicep ^
        --parameters projectName=%PROJECT_NAME%
)

if errorlevel 1 (
    echo [X] Template validation failed
    exit /b 1
)
echo [OK] Template validation passed

echo.
set /p CONFIRM="Continue with deployment? (yes/no): "
if not "%CONFIRM%"=="yes" (
    echo [*] Deployment cancelled
    exit /b 0
)

echo.
echo [*] Deploying infrastructure...
echo.

if not "%PARAM_FILE%"=="" (
    call az deployment group create ^
        --resource-group %RESOURCE_GROUP% ^
        --template-file main.bicep ^
        --parameters %PARAM_FILE% ^
        --parameters projectName=%PROJECT_NAME%
) else (
    call az deployment group create ^
        --resource-group %RESOURCE_GROUP% ^
        --template-file main.bicep ^
        --parameters projectName=%PROJECT_NAME%
)

if errorlevel 1 (
    echo [X] Deployment failed
    exit /b 1
)

echo.
echo [OK] Deployment completed successfully!
echo.
echo [*] Retrieving outputs...
call az deployment group show --resource-group %RESOURCE_GROUP% --query properties.outputs -o json
echo.
echo [SUCCESS] Infrastructure deployment complete!
echo.
