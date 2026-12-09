# Run in the on-premises Exchange Management Shell.
$ErrorActionPreference = 'Stop'
Get-Mailbox -ResultSize Unlimited | Select-Object DisplayName, PrimarySmtpAddress
Get-TransportRule | Sort-Object Priority | Select-Object Priority, Name, State, Mode, Description
