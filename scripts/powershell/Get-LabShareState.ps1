#Requires -Version 5.1
#Requires -Modules SmbShare
<#
.SYNOPSIS
Read-only inspection of five lab shares and the configured filesystem ACLs.
.NOTES
Run on DC01 with approved read access. Output is local only; never publish raw ACLs.
#>
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'DC01' -or (Get-CimInstance Win32_ComputerSystem).Domain -ne 'trustz3ro.test') {
    throw 'Run only on the isolated Trustz3ro lab DC01.'
}
$server = Get-SmbServerConfiguration
[pscustomobject]@{
    SMB1Enabled = $server.EnableSMB1Protocol
    SigningRequired = $server.RequireSecuritySignature
    RejectUnencryptedAccess = $server.RejectUnencryptedAccess
}
foreach ($department in 'Cybersecurity','IT','HR','Finance','Operations') {
    $shareName = $department + '$'
    $share = Get-SmbShare -Name $shareName -ErrorAction Stop
    $acl = Get-Acl -LiteralPath $share.Path
    $shareAcl = @(Get-SmbShareAccess -Name $shareName)
    $account = 'TRUSTZ3RO\DL_' + $department + '_RW'
    $allowChange = @($shareAcl | Where-Object {
        $_.AccountName -eq $account -and $_.AccessControlType -eq 'Allow' -and $_.AccessRight -eq 'Change'
    }).Count -gt 0
    $allowModify = @($acl.Access | Where-Object {
        $_.IdentityReference.Value -eq $account -and $_.AccessControlType -eq 'Allow' -and
        ($_.FileSystemRights -band [System.Security.AccessControl.FileSystemRights]::Modify) -eq [System.Security.AccessControl.FileSystemRights]::Modify
    }).Count -gt 0
    [pscustomobject]@{
        Share = $shareName
        EncryptedPolicy = $share.EncryptData
        AccessBased = $share.FolderEnumerationMode -eq 'AccessBased'
        CachingNone = $share.CachingMode -eq 'None'
        ExpectedShareGrant = $allowChange
        ExpectedNtfsGrant = $allowModify
    }
}
# Output checks expected grants; it does not calculate effective access or rule out extra ACEs.
