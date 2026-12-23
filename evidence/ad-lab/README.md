# Sanitized evidence register
This folder contains transcribed outcomes, not original logs. It is based on the December 21–23, 2026 hands-on lab records. No screenshots are included in this milestone: raw captures can contain usernames, SIDs, certificate or ticket details, license material, and host identifiers.

| ID | Evidence originally recorded | Public representation |
|---|---|---|
| AD-01 | Hyper-V and private switch state | Architecture diagram and environment table |
| AD-02 | AD domain/forest/GC and logon shares | Deployment case study |
| AD-03 | Domain membership, DNS and secure channel | Validation summary |
| AD-04 | OU and nested group output | RBAC table |
| AD-05 | Before/after ACL backups, SMB ACL export | Permission-layer summary |
| AD-06 | Standard-user access testing | Test matrix |
| AD-07 | Directory removal, SMB session and ticket observations | Revocation case study |
| AD-08 | Windows time monitoring, Kerberos events | Troubleshooting summary |

See [recorded test matrix](test-results.csv), [RBAC documentation](../../docs/ad-lab/rbac-and-permissions.md), and [revocation case study](../../docs/ad-lab/revocation-case-study.md).

## Future public evidence checklist
- Export only minimum required values. Do not publish original EVTX, registry, ACL backup, full logs, hashes or ticket details.
- Review visible pixels, document metadata, filenames, hidden layers and cropping before publishing screenshots.
- Keep raw material in a separate private storage location, outside the Git working tree.
- Label synthetic examples or transcribed observations as such. Include endpoint role, date, test intent, expected and observed outcomes, limitations.
- Keep an approved sanitized copy; never assume a Git deletion removes prior history.
