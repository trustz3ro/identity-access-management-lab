#Requires -Version 5.1
#Requires -Modules ActiveDirectory
<#
.SYNOPSIS
Inspect directory and AGDLP configuration in the isolated lab.
.NOTES
Read-only; no credentials required in source. Run on DC01 or an authorized RSAT host.
Reconstructed from manual lab checks; test on the lab before relying on output.
#>
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$domain = Get-ADDomain
if ($domain.DNSRoot -ne 'trustz3ro.test') {
    throw 'This example is restricted to the fictional trustz3ro.test domain.'
}
$root = "OU=Trustz3ro,$($domain.DistinguishedName)"
$roles = 'GG_Cybersecurity_Analysts','GG_IT_Support','GG_HR_Staff','GG_Finance_Staff','GG_Operations_Staff'
$resources = 'DL_Cybersecurity_RW','DL_IT_RW','DL_HR_RW','DL_Finance_RW','DL_Operations_RW'
$ous = @(Get-ADOrganizationalUnit -SearchBase $root -Filter *)
$computer = Get-ADComputer -Identity CLIENT01 -Properties DNSHostName
[pscustomobject]@{
    Domain = $domain.DNSRoot
    DomainMode = [string]$domain.DomainMode
    ForestMode = [string](Get-ADForest).ForestMode
    CustomOUCount = $ous.Count
    ClientEnabled = $computer.Enabled
    ClientInWorkstationsOU = $computer.DistinguishedName -eq "CN=CLIENT01,OU=Workstations,$root"
}
for ($i = 0; $i -lt $roles.Count; $i++) {
    $role = Get-ADGroup -Identity $roles[$i]
    $resource = Get-ADGroup -Identity $resources[$i]
    $direct = @(Get-ADGroupMember -Identity $resource)
    $recursive = @(Get-ADGroupMember -Identity $resource -Recursive)
    [pscustomobject]@{
        Role = $role.Name
        Resource = $resource.Name
        ExpectedScopes = ($role.GroupScope -eq 'Global' -and $resource.GroupScope -eq 'DomainLocal')
        SecurityCategories = ($role.GroupCategory -eq 'Security' -and $resource.GroupCategory -eq 'Security')
        Nested = @($direct | Where-Object DistinguishedName -eq $role.DistinguishedName).Count -gt 0
        RecursiveMemberCount = $recursive.Count
    }
}
