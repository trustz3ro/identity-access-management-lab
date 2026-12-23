# Enterprise IAM architecture
## Network and trust boundary
```mermaid
flowchart TB
  internet["Internet (servicing only)"]
  subgraph host["Hyper-V host"]
    tmp["Default Switch / temporary NAT"]
    subgraph isolated["Trustz3ro-IAM-Lab / private switch"]
      dc["DC01 | 10.10.10.10 | AD DS, DNS, KDC, SMB"]
      client["CLIENT01 | 10.10.10.20 | Domain workstation"]
      dc <-->|DNS, LDAP, Kerberos, SMB| client
    end
    tmp -. temporary NIC removed .-> dc
    tmp -. temporary NIC removed .-> client
  end
  internet <--> tmp
```
Private switch isolates the permanent guest NICs from the host network. No default gateway is configured. DHCP was not available, so static addresses were assigned. Temporary servicing paths are historical, not active. The host still administers the virtualization layer.

## Directory and group architecture
```mermaid
flowchart TD
  domain["trustz3ro.test"] --> dcou["Domain Controllers / built-in"]
  domain --> root["Trustz3ro OU"]
  root --> users["Users"]
  root --> groups["Groups"]
  root --> ws["Workstations / CLIENT01"]
  root --> other["Servers / Privileged Accounts / Service Accounts / Disabled Accounts"]
  users --> dept["IT / Cybersecurity / HR / Finance / Operations"]
  groups --> roles["Role Groups / Global"]
  groups --> res["Resource Groups / Domain Local"]
```

## Authorization path (before revocation)
```mermaid
flowchart LR
  a["Test analyst"] --> g["GG_Cybersecurity_Analysts"]
  g --> dl["DL_Cybersecurity_RW"]
  dl --> share["Cybersecurity$ / SMB Change"]
  dl --> ntfs["Cybersecurity folder / NTFS Modify"]
  share --> effective["Both layers must authorize"]
  ntfs --> effective
```

## Kerberos and revocation
```mermaid
sequenceDiagram
  participant C as CLIENT01
  participant K as DC01 KDC
  participant S as DC01 SMB
  C->>K: Request TGT
  K-->>C: TGT
  C->>K: Request CIFS service ticket
  K-->>C: Service ticket
  C->>S: Authenticate to SMB
  S-->>C: ACL-based authorization
  Note over K,S: Administrator removes role membership
  Note over C,S: Existing ticket, token or session may persist
  C->>K: Fresh ticket after cache refresh
  C->>S: Reattempt access
  S-->>C: Denied (observed)
```
Diagram is conceptual; packet exchanges and PAC contents were not captured.
