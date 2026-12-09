# Run on a DC with the ActiveDirectory and GroupPolicy management modules.
param([string]$Domain = 'group9.local', [string]$User = 'u21')
$ErrorActionPreference = 'Stop'
Get-ADForest -Identity $Domain
$directory = Get-ADDomain -Identity $Domain
$controllers = Get-ADDomainController -Filter * -Server $Domain
$controllers | Select-Object HostName, IPv4Address, Site
foreach ($dc in $controllers) {
    Write-Output "Querying $($dc.HostName)"
    Get-ADUser -Identity $User -Server $dc.HostName | Select-Object SamAccountName, DistinguishedName
}
Get-GPInheritance -Target $directory.DistinguishedName -Domain $Domain
