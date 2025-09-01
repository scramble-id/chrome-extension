# Chrome Extension Deployment Scripts

This repository contains PowerShell scripts to automate the installation and removal of a Chrome extension for all users on a Windows machine via registry policies.

## Contents

- `installationScript.ps1`  
	Silently installs a specified Chrome extension by adding it to the Windows registry policy (`ExtensionInstallForcelist`). Requires administrator privileges.

- `removalScript.ps1`  
	Removes the extension from the registry policy and cleans up any managed configuration (`ExtensionSettings`). Also requires administrator privileges.

## Usage

### Installation

1. Right-click `installationScript.ps1` and select **Run as Administrator**.
2. The script will:
	 - Create necessary registry keys if missing.
	 - Add the extension to Chrome’s force-install list.
	 - The extension will be installed the next time Chrome is opened.

### Removal

1. Right-click `removalScript.ps1` and select **Run as Administrator**.
2. The script will:
	 - Remove the extension from the force-install list.
	 - Remove any managed configuration for the extension.
	 - Advise you to reload Chrome policies or restart Chrome.

## Extension Details

- **Extension ID:** `coehbblmkfebjohokjilnogjgkaalbnc`
- **Update URL:** `https://clients2.google.com/service/update2/crx`

## Notes

- Administrator privileges are required for both scripts.
- After running either script, restart Chrome or reload policies (`chrome://policy`) for changes to take effect.
- Verify extension status at `chrome://policy` and `chrome://extensions/`.
