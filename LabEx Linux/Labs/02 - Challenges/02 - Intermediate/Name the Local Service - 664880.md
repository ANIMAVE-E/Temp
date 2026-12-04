# Name the Local Service

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Host Name Resolution, Connectivity Testing, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-name-the-local-service-664880](https://labex.io/labs/linux-name-the-local-service-664880) |

> Add a local hostname mapping so a prepared client can reach a local release service by name.

## Steps

1. Introduction
2. Name the Local Service *(checked)*
3. Summary

---

## 1. Introduction

A release validation script has been updated to use a service name instead of a raw IP address. That makes the script easier to read, but only if this machine knows where that local service name points.

Your job is to leave this machine able to resolve the prepared service name and capture the service response from the named URL.

## 2. Name the Local Service

The release team left a local service running and handed you the service name that the client should use. The service itself is ready, but the machine has not been taught how to resolve that local name yet.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The service is already running on the local machine.

The local service name still needs to be made usable on this machine.

### Scope

- Service name: `release-api.local`
- Local address: `127.0.0.1`
- Client URL: `http://release-api.local:18154/status.txt`
- Name-resolution file: `/etc/hosts`
- Result folder: `service-name-check`

### Your Goal

The local client should be able to use the service name instead of a raw IP address.

When you are finished, `release-api.local` must resolve to `127.0.0.1` on this machine, and `service-name-check/response.txt` must contain the readiness response from `http://release-api.local:18154/status.txt`.

### Acceptance Criteria

- `release-api.local` resolves locally to the intended loopback address.
- The named URL can be reached directly from this machine.
- `service-name-check/response.txt` contains the service readiness response.

### Hints

<details>
<summary>How can I check a local name?</summary>

`getent hosts release-api.local` asks the system name service how that name resolves.

</details>

<details>
<summary>Why might editing need sudo?</summary>

`/etc/hosts` is a system file, so normal users can read it but need elevated permission to change it.

</details>

*This step is checked by the lab.*

## 3. Summary

You connected a local service name to the loopback address, confirmed the system could resolve it, and captured a readiness response from the named URL. This is a common first step when a local client or script is written to use service names instead of raw addresses.

