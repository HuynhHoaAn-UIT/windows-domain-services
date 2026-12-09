# Run from a domain client in the user's interactive session.
param([string]$DnsServer = '10.0.0.5', [string]$Domain = 'group9.local', [string]$FileServer = '10.0.0.31')
Resolve-DnsName -Name $Domain -Server $DnsServer
Resolve-DnsName -Name "www.$Domain" -Server $DnsServer
Resolve-DnsName -Name $Domain -Type MX -Server $DnsServer
Test-NetConnection -ComputerName $FileServer -Port 445
Get-SmbMapping | Select-Object LocalPath, RemotePath, Status
