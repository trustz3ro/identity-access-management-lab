#Requires -Version 5.1
<#
.SYNOPSIS
Check read access to departmental sample files from an actual standard user session.
.NOTES
Read-only. Run on CLIENT01 as the intended test account. Access errors are not automatically
permission denials: the error category is preserved and uncertain cases require investigation.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('Cybersecurity','IT','HR','Finance','Operations','None')][string]$ExpectedDepartment)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$system = Get-CimInstance Win32_ComputerSystem
if ($system.Name -ne 'CLIENT01' -or $system.Domain -ne 'trustz3ro.test' -or -not $system.PartOfDomain) {
    throw 'Run only on the domain-joined isolated lab client.'
}
if ($env:USERDOMAIN -ne 'TRUSTZ3RO') { throw 'Use a test domain account, not a local account.' }
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run as a standard user, not an elevated administrator.'
}
foreach ($department in 'Cybersecurity','IT','HR','Finance','Operations') {
    $path = '\\dc01.trustz3ro.test\' + $department + '$\Department-Information.txt'
    $expected = if ($department -eq $ExpectedDepartment) { 'Allow' } else { 'Deny' }
    $actual = 'Unknown'
    try {
        $null = Get-Content -LiteralPath $path -TotalCount 1 -ErrorAction Stop
        $actual = 'Allow'
    } catch {
        if ($_.CategoryInfo.Category -eq 'PermissionDenied' -or $_.Exception -is [System.UnauthorizedAccessException]) {
            $actual = 'Deny'
        } else {
            $actual = 'Inconclusive'
        }
    }
    [pscustomobject]@{
        Department = $department
        Expected = $expected
        Observed = $actual
        Match = $actual -eq $expected
    }
}
