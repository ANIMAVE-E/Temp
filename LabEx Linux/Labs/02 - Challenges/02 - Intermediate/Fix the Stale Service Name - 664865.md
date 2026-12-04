# Fix the Stale Service Name

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, Connectivity Testing, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-fix-the-stale-service-name-664865](https://labex.io/labs/linux-fix-the-stale-service-name-664865) |

> Correct a stale local hostname mapping so a prepared client reaches the current service endpoint.

## Steps

1. Introduction
2. Fix the Stale Service Name *(checked)*
3. Summary

---

## 1. Introduction

A release check already uses a readable service name, but the local mapping for that name is outdated. The client is looking in the right place by name, while the machine is sending that name to the wrong local address.

Your job is to leave the service name pointing at the current local endpoint and capture the service response from the named URL.

## 2. Fix the Stale Service Name

The release client is supposed to use `release-api.local`, but the local mapping was copied from an older test endpoint. The service is running; the name is the part that needs attention.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The client URL is `http://release-api.local:18155/status.txt`, and the current service address is `127.0.0.1`.

`/etc/hosts` already contains a `release-api.local` entry, but it may not match the current endpoint.

The service is already running on the local machine.

### Scope

- Service name: `release-api.local`
- Current service address: `127.0.0.1`
- Client URL: `http://release-api.local:18155/status.txt`
- Local mapping file: `/etc/hosts`
- Result folder: `stale-name-check`

### Your Goal

The named local service should reach the current endpoint.

When you are finished, active `release-api.local` entries must point to `127.0.0.1`, and `stale-name-check/response.txt` must contain the readiness response from `http://release-api.local:18155/status.txt`.

### Acceptance Criteria

- Active local entries for `release-api.local` point to the current service address.
- The named URL reaches the current service.
- `stale-name-check/response.txt` contains the current readiness response.

### Hints

<details>
<summary>How can I see the stale value?</summary>

Compare `getent hosts release-api.local` with the current service address shown in the scope.

</details>

<details>
<summary>How can I avoid leaving two active entries?</summary>

Make a clean copy of `/etc/hosts` without the stale `release-api.local` line, then write back a single current mapping.

</details>

*This step is checked by the lab.*

## 3. Summary

You diagnosed a stale local service-name mapping, corrected it to the current endpoint, and captured proof that the named URL reaches the current service. This mirrors a common handoff issue where scripts are correct by name but the machine's local mapping is outdated.

