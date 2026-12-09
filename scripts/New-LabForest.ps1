# Run on the first Windows Server with a static IP. Promotion restarts this host.
#Requires -RunAsAdministrator
param([string]$Domain = 'group9.local', [string]$NetBIOS = 'UIT')
$ErrorActionPreference = 'Stop'
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName $Domain -DomainNetbiosName $NetBIOS -InstallDns
