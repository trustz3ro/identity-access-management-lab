# Enterprise IAM roadmap
## Completed foundation (December 21–23, 2026)
- [x] Private Hyper-V network and two Windows evaluation guests
- [x] AD DS, DNS and client domain join
- [x] Custom OU hierarchy, standard test user, 10 security groups
- [x] Five protected departmental SMB shares and NTFS ACLs
- [x] Standard-user positive and negative access tests
- [x] Role removal, fresh access denial and Kerberos investigation
- [x] Sanitized public evidence summary
## Next milestones
- [ ] GPO baseline: capture existing policy, test a scoped GPO, verify gpresult, document rollback.
- [ ] Audit hardening: generate and correlate group-change, Kerberos service-ticket and share access events; verify retention.
- [ ] Live joiner/mover/leaver: approval-backed account actions in AD, old access removed, new access confirmed, leaver sessions reviewed.
- [ ] Privileged identity: separate administrative roles and delegated permissions; validate standard-user boundaries.
- [ ] Access review: map existing Python plans to approved AD actions, dry run first, prevent direct unauthorized grants.
- [ ] PowerShell automation: idempotent provisioning, structured logging, validation and rollback; execute only after approval.
- [ ] Recovery and expansion: test backup/restore, separate SMB server from DC, consider a second DC on suitable hardware.
- [ ] Cloud identity comparison: AD versus Entra ID, hybrid design and governance; no school tenant changes implied.
