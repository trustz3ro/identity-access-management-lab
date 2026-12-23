# Case study: entitlement removal versus active access
**Objective:** Remove a simulated analyst's Cybersecurity role and establish whether access is actually revoked.

| Stage | Observed result |
|---|---|
| Baseline | Role membership present; Cybersecurity share accessible; server recorded one open handle |
| Directory update | Global role membership removed; direct links empty; recursive resource membership empty; role nesting preserved |
| Existing session | Resource remained readable after directory change; an attempted session close did not confirm a matching session was terminated |
| Ticket refresh | Kerberos cache purged; fresh TGT obtained; a new resource access attempt denied |
| Further logon observation | Cached interactive and unlock events appeared; stale group observation remained |
| Client restart | Fresh authentication; stale group no longer observed; resource denied; ordinary domain SYSVOL/NETLOGON access retained |

## Interpretation
Directory group membership, a process access token, tickets and an application session are distinct layers. Updating membership does not rebuild every token or close existing handles. Ticket cache refresh is not equivalent to a full interactive logon. A reboot was part of this experiment, not a universal production requirement.

DC audit records included six TGT requests for the simulated user during the test window; successful records examined showed result 0x0 and ticket/session encryption type 0x12 (AES256). A cached interactive logon (4624 type 11) and an unlock (type 7) can coexist with separate network authentication activity. No raw identifiers, ticket hashes, user account details or event messages are published. No PAC or packet capture was inspected; the exact cause of cached-logon behavior is not established. Observed manual timeline is not an inherent revocation SLA.

## Operational approach
1. Record approved entitlement removal and verify fresh directory membership.
2. Examine impacted application sessions and open files; coordinate closure rather than indiscriminately disrupting users.
3. Refresh tickets or sign out and back in as appropriate; verify the current token.
4. Test actual resource access and unrelated baseline access as the affected user.
5. Capture success or failure, audit correlation, and outstanding uncertainty.

## Reference
- [Microsoft Learn: Kerberos event 4768](https://learn.microsoft.com/windows/security/threat-protection/auditing/event-4768)
- [Microsoft Learn: logon event 4624](https://learn.microsoft.com/windows/security/threat-protection/auditing/event-4624)
- [Microsoft Learn: cached domain logon information](https://learn.microsoft.com/en-us/troubleshoot/windows-server/user-profiles-and-logon/cached-domain-logon-information)
