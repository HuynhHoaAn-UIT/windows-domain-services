# Run elevated on a cluster node with FailoverClusters installed.
param([string]$Cluster = 'FileCluster')
$ErrorActionPreference = 'Stop'
Get-IscsiSession
Get-Disk | Select-Object Number, FriendlyName, BusType, OperationalStatus
Get-ClusterNode -Cluster $Cluster | Select-Object Name, State
Get-ClusterGroup -Cluster $Cluster | Select-Object Name, OwnerNode, State
Get-ClusterResource -Cluster $Cluster | Select-Object Name, ResourceType, State
