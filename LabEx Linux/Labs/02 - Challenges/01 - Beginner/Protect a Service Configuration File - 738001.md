# Protect a Service Configuration File

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, File Ownership, Remediation Validation |
| Lab page | [https://labex.io/labs/linux-protect-a-service-configuration-file-738001](https://labex.io/labs/linux-protect-a-service-configuration-file-738001) |

> Protect a service configuration from unrelated users while keeping its dedicated identity able to run and write logs.

## Steps

1. Introduction
2. Protect the Dedicated Service Configuration *(checked)*
3. Summary

---

## 1. Introduction

Another DeskLite component uses its own service identity. Its configuration and logging directory allow unnecessary access. Restore the least access needed for a working service, using the identity and permission techniques from the guided lab.

## 2. Protect the Dedicated Service Configuration

### Current Situation

The DeskLite notification component runs under the prepared `notifyapp` identity. Its configuration and log directory allow unnecessary access by other local accounts. The service is currently healthy.

### Scope

- Workspace: `/srv/notify-files`; configuration: `service.conf`; log directory: `logs`, containing `events.log`.
- Service user and group: `notifyapp`. Use `nobody` as the unrelated test identity; `root` is the configuration administrator.
- Prepared helper: `restart.sh`; health endpoint: `http://127.0.0.1:8081/health`.
- Change only ownership and permissions on the listed course paths. Keep configuration contents, application implementation, accounts, and platform access intact.

### Your Goal

The administrator owns and maintains the configuration. The dedicated service can read it but cannot change or replace it. Unrelated users cannot read or write it. The service retains enough log access to start and record requests, while unrelated users cannot modify its logs.

### Acceptance Criteria

1. The original configuration content remains; `notifyapp` can read it but cannot write it or replace it through a writable parent directory.
2. `nobody` cannot read or write the configuration.
3. `notifyapp` can write/traverse the log directory and append the existing log; `nobody` cannot modify either.
4. After the provided restart, the original process runs as `notifyapp`, `/health` returns its original successful response, and real health requests are logged.
5. No written report is required.

### Hints

<details>
<summary>Map each audience to its required access</summary>

Use ownership and the owner/group/others permission groups from the guided lab. Configuration and logs have different write requirements.

</details>

<details>
<summary>Test the identities rather than only reading mode numbers</summary>

The guided lab used `sudo -u` for selected identity checks. Remember that directories need traversal access and that a writable parent can allow file replacement.

</details>

*This step is checked by the lab.*

## 3. Summary

You used ownership and permission modes to separate administrator maintenance, service access, and unrelated access. Identity-based tests and a real restart confirmed that protecting configuration did not remove the service's ability to run and log requests.

