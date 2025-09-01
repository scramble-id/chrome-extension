# SCRIPT TO SILENTLY INSTALL A CHROME EXTENSION VIA REGISTRY
# Author: Gemini
# Description: This script forces the installation of a specified Chrome extension
#              for all users on a Windows machine by adding a policy to the
#              Windows Registry. This method requires Administrator privileges.

# --------------------------------------------------------------------------------------
# --- PARAMETERS ---
# --------------------------------------------------------------------------------------

# The ID of the Chrome extension you want to install.
# This ID is from the extension's URL on the Chrome Web Store.
$extensionId = "coehbblmkfebjohokjilnogjgkaalbnc"

# The update URL for the Chrome Web Store.
# This URL tells Chrome where to check for the extension and download it.
$updateUrl = "https://clients2.google.com/service/update2/crx"

# The base registry key path where the Chrome policies are stored.
# HKEY_LOCAL_MACHINE ensures the policy applies to all users on the machine.
$baseRegPath = "HKLM:\SOFTWARE\Policies\Google\Chrome"

# The registry sub-key name for the extension installation force list.
# This key is where Chrome expects to find the numbered extension values.
$policyKeyName = "ExtensionInstallForcelist"

# --------------------------------------------------------------------------------------
# --- SCRIPT LOGIC ---
# --------------------------------------------------------------------------------------

# Check for Administrator privileges
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This script must be run with Administrator privileges." -ForegroundColor Red
    Write-Host "Please right-click the PowerShell script and select 'Run as Administrator'." -ForegroundColor Red
    exit
}

Write-Host "Starting silent installation of Chrome extension '$extensionId'..." -ForegroundColor Yellow

# Step 1: Create the base registry path if it doesn't exist.
try {
    if (-not (Test-Path -Path $baseRegPath)) {
        Write-Host "Creating base registry path: $baseRegPath"
        New-Item -Path $baseRegPath -Force | Out-Null
    }
} catch {
    Write-Host "Error creating base registry key. Please ensure you have permissions." -ForegroundColor Red
    exit
}

# Step 2: Create the policy sub-key for the extension list if it doesn't exist.
$policyRegPath = "$baseRegPath\$policyKeyName"
try {
    if (-not (Test-Path -Path $policyRegPath)) {
        Write-Host "Creating policy key: $policyRegPath"
        New-Item -Path $policyRegPath -Force | Out-Null
    }
} catch {
    Write-Host "Error creating policy key. Error details: $_" -ForegroundColor Red
    exit
}

# Step 3: Find the next available integer index for the new extension.
# This ensures we don't overwrite any other extensions already in the list.
$existingKeys = Get-Item -Path $policyRegPath
$lastIndex = 0
if ($existingKeys.Property) {
    # Filter for numeric property names and find the maximum number.
    $lastIndex = ($existingKeys.Property | Where-Object { $_ -match '^\d+$' } | Measure-Object -Maximum -Property Name).Maximum
}
$newIndex = $lastIndex + 1

# Step 4: Set the new registry value with the correct extension information.
try {
    $newExtensionEntry = "$extensionId;$updateUrl"
    Set-ItemProperty -Path $policyRegPath -Name "$newIndex" -Type String -Value $newExtensionEntry -Force
    Write-Host "Successfully added extension '$extensionId' to the registry." -ForegroundColor Green
    Write-Host "The extension will be installed the next time Chrome is opened." -ForegroundColor Green
} catch {
    Write-Host "An error occurred while setting the registry value." -ForegroundColor Red
    Write-Host "Error details: $_" -ForegroundColor Red
}

# --- UNINSTALLATION/REMOVAL INSTRUCTIONS ---
# To remove the extension, you can simply delete the specific registry value.
# For example, to remove the entry for this specific extension:
# Get-ItemProperty -Path $policyRegPath | Select-Object -ExpandProperty PSObject.Properties | `
# Where-Object {$_.Value -like "*$extensionId*"} | `
# ForEach-Object {Remove-ItemProperty -Path $policyRegPath -Name $_.Name}
#
# Remember to close and reopen Chrome after making changes for them to take effect.
