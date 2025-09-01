$extensionId = "coehbblmkfebjohokjilnogjgkaalbnc"
# --- Remove from ExtensionInstallForcelist ---
$forcelistPath = "HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist"
if (Test-Path $forcelistPath) {
    $properties = Get-ItemProperty -Path $forcelistPath
    foreach ($property in $properties.PSObject.Properties) {
        if ($property.Value -is [string] -and $property.Value -like "$extensionId*") {
            Remove-ItemProperty -Path $forcelistPath -Name $property.Name -Force
            Write-Host "Removed force-install entry: $($property.Name)"
        }
    }
} else {
    Write-Host "ExtensionInstallForcelist path does not exist. No force-install entry to remove."
}

# --- Remove the Managed Configuration from ExtensionSettings ---
# This assumes the configuration was set using the correct HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionSettings path
$extensionSettingsBasePath = "HKLM:\SOFTWARE\Policies\Google\Chrome"
$extensionSettingsPolicyName = "ExtensionSettings"

# Check if the ExtensionSettings policy value exists
try {
    $currentSettings = Get-ItemProperty -Path $extensionSettingsBasePath -Name $extensionSettingsPolicyName -ErrorAction Stop
    $settingsJson = $currentSettings.$extensionSettingsPolicyName
    $settingsObject = $settingsJson | ConvertFrom-Json # Convert JSON string to PowerShell object
    $policyExists = $true
} catch {
    $policyExists = $false
    Write-Host "The '$extensionSettingsPolicyName' policy does not exist or is malformed."
}

if ($policyExists) {
    # Check if our specific extension's ID is a property in the settings object
    if ($settingsObject.PSObject.Properties.Name -contains $extensionId) {
        Write-Host "Found configuration for $extensionId in ExtensionSettings,Removing it."
        # Remove the specific extension's configuration entry
        $settingsObject.Remove($extensionId)

        # Re-serialize and update the policy. If no other extensions are left, remove the entire policy.
        if ($settingsObject.Count -gt 0) {
            $updatedJsonString = $settingsObject | ConvertTo-Json -Compress -Depth 10
            Set-ItemProperty -Path $extensionSettingsBasePath -Name $extensionSettingsPolicyName -Value $updatedJsonString -Force
            Write-Host "Updated ExtensionSettings policy (removed $extensionId config)."
        } else {
            # If no more extension configs, remove the whole ExtensionSettings policy
            Remove-ItemProperty -Path $extensionSettingsBasePath -Name $extensionSettingsPolicyName -Force
            Write-Host "Removed entire ExtensionSettings policy as no other extensions were configured."
        }
    } else {
        Write-Host "Configuration for $extensionId not found in ExtensionSettings. No action needed."
    }
}

Write-Host "`n--- Done ---"
Write-Host "Close and open the browser or reload policies by visiting chrome://policy"
Write-Host "Verify removal at chrome://policy (ExtensionSettings should be clean for your extension) and chrome://extensions/."