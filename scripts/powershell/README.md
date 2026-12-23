# PowerShell inspection scripts
These scripts are reconstructed, read-only examples derived from manual December 2026 lab checks. Windows PowerShell 5.1 with appropriate AD DS/RSAT or SMB modules is required. They do not embed credentials, modify memberships, terminate sessions, write reports automatically, or perform a production compliance assessment.

| File | Run on | Purpose |
|---|---|---|
| [Get-LabDirectoryState.ps1](Get-LabDirectoryState.ps1) | DC01 or authorized RSAT | Inspect OU count, computer location, group scopes, group nesting and recursive member counts |
| [Get-LabShareState.ps1](Get-LabShareState.ps1) | DC01 | Inspect expected grants and SMB controls |
| [Test-LabClientAccess.ps1](Test-LabClientAccess.ps1) | CLIENT01 as standard domain user | Read test each department, distinguish explicit denial from inconclusive errors |

Examples, after reviewing file contents:
```powershell
.\Get-LabDirectoryState.ps1
.\Get-LabShareState.ps1
.\Test-LabClientAccess.ps1 -ExpectedDepartment None
```
For an authorized Cybersecurity role use Cybersecurity instead of None. At the recorded final checkpoint the role was removed. Do not restore it merely to run a test. The script's read checks do not replace the separate create/modify/delete manual tests.

**Validation status:** authoring review only; these packaged versions have not been executed on Windows or connected to the lab. Confirm rights and actual behavior on the lab. Use local logs only, review before exporting. Microsoft references: [Get-ADGroupMember](https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adgroupmember), [Get-SmbShareAccess](https://learn.microsoft.com/powershell/module/smbshare/get-smbshareaccess).
