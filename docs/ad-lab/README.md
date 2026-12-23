# Enterprise Active Directory IAM lab
**Milestone: December 21–23, 2026.** Hands-on implementation extending the existing CSV/Python governance simulation. All systems and identities in this case study are fictional lab objects. The documentation is a sanitized reconstruction of observed results, not raw logs or a production deployment guide.

## Deployment summary
| Component | Configuration |
|---|---|
| Hypervisor | Windows 11, Hyper-V, isolated private virtual switch |
| DC01 | Windows Server 2025 Standard Evaluation, Generation 2, 2 vCPUs, dynamic 2–6 GiB |
| CLIENT01 | Windows 11 Enterprise Evaluation, Generation 2, 2 vCPUs, dynamic 4–6 GiB, vTPM and Secure Boot |
| Directory | trustz3ro.test, Windows Server 2025 forest/domain functional levels, single writable GC/DC |
| Networking | DC01 10.10.10.10/24; CLIENT01 10.10.10.20/24; client DNS DC01; no default route |
| Resources | Five departmental SMB shares hosted on DC01 for resource-constrained lab only |

## Implementation sequence
1. Enable Hyper-V on the host and create a private switch. Build and install evaluation VMs, verify Secure Boot and client vTPM.
2. Temporarily attach a separate Default Switch adapter to each guest for licensing, updates and Defender signatures; remove afterward. No school tenant is connected.
3. Configure static IPv4 addresses and DNS; install AD DS and promote DC01 to the first DC with DNS. Protect the DSRM credential; never store it in source control.
4. Verify services, DNS A/SRV records, SYSVOL/NETLOGON, DC advertising and locator tests. Use DNS and TCP checks instead of relying solely on ICMP.
5. Join CLIENT01 using authorized credentials, restart, verify domain membership and secure channel; move CLIENT01 into the workstation OU.
6. Create 15 protected custom OUs, provision a standard employee with password change required, and configure departmental AGDLP groups and resources.
7. Validate effective access from an unprivileged user and repeat after entitlement removal.

## Read-only checks
Run from the appropriate host or guest; check hostname and identity first.
```powershell
# Hyper-V host
Get-VM
Get-VMSwitch
Get-VMNetworkAdapter -VMName DC01,CLIENT01
# DC01
Get-ADDomain
Get-ADForest
Get-Service NTDS,DNS,KDC,Netlogon,DFSR,ADWS,W32Time
dcdiag /test:Advertising /test:LocatorCheck
# CLIENT01
Resolve-DnsName _ldap._tcp.dc._msdcs.trustz3ro.test -Type SRV
Resolve-DnsName _kerberos._tcp.trustz3ro.test -Type SRV
Test-ComputerSecureChannel -Verbose
w32tm /query /status
```
Verification: A and SRV records resolved, seven selected TCP ports reachable from the client, secure channel true, DomainAuthenticated profile, core DC services running. DFSR state 4 and shares present after initial warnings. This does not prove UDP reachability, all dcdiag tests, or inter-DC replication (only one DC exists).

## Scope
The prior Python validators model governance decisions; they do not provision Active Directory. The new PowerShell scripts are separately maintained, read-only inspection examples reconstructed from lab commands; they have not been run as packaged scripts on a live domain. The public results reflect the actual recorded manual steps. A production deployment requires redundant DCs, member file servers, a recovery plan, approved time sources and change management.
