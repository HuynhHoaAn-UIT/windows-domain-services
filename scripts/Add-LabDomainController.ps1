# Run on the second Windows Server after setting its DNS resolver to DC1.
# Promotion prompts for the recovery password and restarts the host.
#Requires -RunAsAdministrator
param([string]$Domain = 'group9.local')
$ErrorActionPreference = 'Stop'
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSDomainController -DomainName $Domain -Credential (Get-Credential) -InstallDns
