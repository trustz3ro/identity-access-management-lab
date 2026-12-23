# RBAC, AGDLP and file authorization
The lab uses **Accounts → Global groups → Domain Local groups → Permissions** (AGDLP). OUs organize directory objects and scope delegation/GPO; they do not themselves grant file access. The exercise used a fictional standard analyst account, with no local Administrators membership observed.

| Role (global security group) | Resource (domain local security group) | Share |
|---|---|---|
| GG_Cybersecurity_Analysts | DL_Cybersecurity_RW | Cybersecurity$ |
| GG_IT_Support | DL_IT_RW | IT$ |
| GG_HR_Staff | DL_HR_RW | HR$ |
| GG_Finance_Staff | DL_Finance_RW | Finance$ |
| GG_Operations_Staff | DL_Operations_RW | Operations$ |

All five role-to-resource group nestings were verified. Initially the analyst belonged to Cybersecurity only. Direct role membership and recursive membership of the resource group were checked independently. At the final checkpoint this role membership had been removed; the account remained enabled.

## Permission layers
- Before: root data folder inherited broad Builtin Users and Creator Owner rights.
- Backed up DACLs across 11 objects; created protected root ACL granting SYSTEM and Administrators FullControl with inheritable ACEs.
- Department folders granted corresponding domain-local group NTFS Modify; sample files inherited those rights. Administrators and SYSTEM retained FullControl.
- Each hidden share granted matching resource group Change and Administrators Full; SMB1 disabled; signing required; encryption enabled per department share; access-based enumeration; caching None.
- Hidden share names and enumeration are not security boundaries. Both SMB and NTFS must allow the requested remote operation.

## Access-test matrix (standard analyst, pre-revocation)
| Action / resource | Expected | Observed |
|---|---|---|
| Cybersecurity sample file read | Allow | Allow |
| Cybersecurity disposable file create | Allow | Allow |
| Cybersecurity disposable file modify | Allow | Allow |
| Cybersecurity disposable file delete | Allow | Allow |
| IT share listing | Deny | Denied |
| HR share listing | Deny | Denied |
| Finance share listing | Deny | Denied |
| Operations share listing | Deny | Denied |

All eight recorded tests matched expectations; only Cybersecurity identity was exercised, not every role or every possible cross-department operation. Share configuration is evidence of encryption policy, not packet-level verification.

For an existing environment, inspect ACLs first. Do not blindly overwrite ACLs or run provisioning scripts on an organizational network. In production, delegate ownership and use a separate file server; apply an approved access matrix and capture before/after access evidence.
