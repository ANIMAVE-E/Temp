# Replace an Exposed Application Token

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Authentication, Permission Modification, Remediation Validation |
| Lab page | [https://labex.io/labs/cybersecurity-replace-an-exposed-application-token-738004](https://labex.io/labs/cybersecurity-replace-an-exposed-application-token-738004) |

> Revoke an exposed practice token, protect its replacement in a file, and preserve authenticated application behavior.

## Steps

1. Introduction
2. Replace the Notification Client Credential *(checked)*
3. Summary

---

## 1. Introduction

An independent DeskLite notification client contains an exposed practice token. Replace it through the local issuer and move the client to protected file-based access, using the same workflow as the guided lab. Keep authenticated ticket access and useful credential-free request events.

## 2. Replace the Notification Client Credential

### Current Situation

The notification client's `sender.sh` contains a literal practice token. The local training issuer still recognizes it as the active credential with management ID `legacy`. A file-reading client option and the same issuer commands used in the guided lab are already available.

### Scope

- Workspace: `/srv/notify-credentials`; editable consumer: `sender.sh`; replacement credential file: `/srv/notify-credentials/api.token`.
- Dedicated client user/group: `notifyclient`; unrelated test identity: `nobody`; configuration administrator: `root`.
- API: `http://127.0.0.1:8081/tickets`; public readiness: `/health`; request events: `/opt/labex-notify-credentials/requests.log`.
- Issuer entry point: `course-token`, supporting the taught `revoke` and `issue` operations. Only local, fictional credentials are involved.
- Keep the issuer, original API/client programs, ticket data, and request logs. Do not alter platform accounts.

### Your Goal

The exposed legacy token no longer grants access. The notification client uses an active replacement from the protected token file, with no credential literals in its script. The intended client retains ticket access, unrelated users cannot read the token file, and useful request events contain no token values.

### Acceptance Criteria

1. The local issuer has revoked the legacy credential; direct old-token, absent-token, and wrong-token requests return `401`.
2. A different, active replacement is stored in the stated file. The administrator owns it, `notifyclient` can read but not write it, and `nobody` cannot read or write it.
3. The saved sender contains neither credential value and successfully retrieves the original ticket through the unchanged client program.
4. The replacement authenticates successfully, `/health` remains available, and actual ticket request events remain without old or new token values.
5. No written investigation or copied scan report is required.

### Hints

<details>
<summary>Remove authority, not only text</summary>

A credential file path is not a credential. Changing a consumer's source does not revoke the value it previously used. The management ID `legacy` is intentionally provided for the issuer operation.

</details>

<details>
<summary>Keep the three audiences distinct</summary>

Use the administrator/service-group/others permission pattern from the guided lab. The client already supports the taught file-reading option, so you do not need to write a token system or change Python code.

</details>

*This step is checked by the lab.*

## 3. Summary

You revoked an exposed credential at its issuer, created and protected a replacement, and moved a working client to file-based access. Actual authenticated and rejected requests established the final boundary while the business feature and useful credential-free logs remained available.

