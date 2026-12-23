# Troubleshooting and security findings
| Symptom | Investigation and outcome | Status |
|---|---|---|
| VM boot/input issue | Opened VMConnect before boot; Basic Session used for standard user | Workaround; exact cause unproven |
| Gateway ICMP timed out | DNS and TCP 443 worked over temporary adapter | Internet reachable for servicing; ICMP cause not confirmed |
| PowerShell terminal launch error | Direct powershell.exe -NoProfile succeeded | Workaround |
| Unsynchronized host/guest time | Windows Time service and polling settings reviewed; 13 host checks over one hour synchronized; both guests reported VM IC source | Stabilized during monitoring; root cause not isolated |
| DFSR 1202/6016, error 1355 during promotion | Later SYSVOL/NETLOGON present and DFSR state 4; selected advertising/locator tests passed | Monitor recurrence; not multi-DC replication evidence |
| PCI event publisher error | Event log warning during server setup | Unresolved, monitor |
| Evaluation and antivirus updates | Temporary internet NIC used; licensing status verified; client signature age went from 461 to zero days | Remediated at observation time; ongoing servicing needed |
| Insufficient VM resources | Dynamic RAM and host headroom reviewed, both guests ultimately running | Recovered; precise cause unproven |
| Standard user enhanced-session logon denied | Basic Session used instead of granting RDP/admin privileges | Least-privilege workaround |
| Delayed access revocation | Directory, ticket, token and session state tested independently | Fresh resource access denied; exact stale token cause not proven |

## Control review
| Finding | Recorded state | Next step |
|---|---|---|
| Domain password minimum | 7 characters | Evaluate stronger minimum and compatibility |
| Account lockout | Threshold 0 | Design threshold and observation window; assess denial-of-service risks |
| Password age/history | Max 42 days; min 1 day; history 24 | Review policy and modern guidance |
| Antivirus/firewall | Enabled, client firewall defaults Block inbound/Allow outbound, signatures updated | Plan ongoing patch and signature servicing |
| SMB | SMB1 off, signing required, per-share encryption | Verify negotiated session security |
| Kerberos encryption | AES256 selected in observed events; legacy advertised types visible | Review permitted types and compatibility before change |
| Audit policy | Kerberos authentication Success; Logon Success and Failure | Extend group changes, service tickets and resource access audit policies; test retention |
| Single DC; shares on DC | Deliberate lab constraint | Member file service, redundancy and recovery design |
| Domain time | Host integration selected, domain peer active on client | Test approved PDC source and intended domain hierarchy in a redesigned lab |

No policy settings in the pending column were applied or validated. The lab is not a production security assessment.
