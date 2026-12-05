# Close the App Validation

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Remote File Transfer, File Copying |
| Lab page | [https://labex.io/labs/linux-close-the-app-validation-664838](https://labex.io/labs/linux-close-the-app-validation-664838) |

> Use endpoint output, port checks, and checksum verification to approve a local release artifact.

## Steps

1. Introduction
2. Close the App Validation *(checked)*
3. Summary

---

## 1. Introduction

The release validation is almost complete. A local service exposes a status endpoint, an artifact, and a checksum file. Before the handoff can close, the service must be reachable and the artifact must be approved only after it matches the published checksum.

Your job is to leave the final validation files in place so the next release step can trust the local service status and the verified artifact.

## 2. Close the App Validation

The release team needs a final local validation handoff. You do not need to write a report; you need to leave behind the concrete files that prove the service was reachable and the artifact was verified.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The local validation service listens on port `18160`.

A local release service is already running.

`release-close/` contains empty handoff folders for the final outputs.

### Scope

- Port to check: `18160`
- Status URL: `http://127.0.0.1:18160/status.txt`
- Artifact URL: `http://127.0.0.1:18160/artifacts/release-package.txt`
- Checksum URL: `http://127.0.0.1:18160/artifacts/release-package.sha256`
- Final approved artifact: `release-close/approved/release-package.txt`
- Useful tools: `ss`, `curl`, `sha256sum`

### Your Goal

The app validation handoff should be ready to close.

When you are finished, `release-close/status.txt` must show the local service is ready, `release-close/downloads/` must contain the downloaded artifact and checksum, and `release-close/approved/release-package.txt` must match the verified artifact. The local service port `18160` must remain reachable.

### Acceptance Criteria

- The local service port is reachable.
- The saved status output shows the release validator is ready.
- The downloaded artifact matches the downloaded checksum file.
- The approved artifact exists and matches the verified download.

### Hints

<details>
<summary>How can I check the listening port?</summary>

`ss -ltn` lists listening TCP sockets. Look for the local port named in the scope.

</details>

<details>
<summary>Where should I run the checksum check?</summary>

The checksum file names `release-package.txt`, so run `sha256sum -c` from the directory where you downloaded both files.

</details>

*This step is checked by the lab.*

## 3. Summary

You closed a small release validation by checking a local port, capturing service status, downloading an artifact and checksum, verifying the artifact, and placing the verified file in an approved handoff folder.

