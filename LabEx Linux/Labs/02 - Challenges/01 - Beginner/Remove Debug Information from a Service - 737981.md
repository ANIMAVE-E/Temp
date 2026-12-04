# Remove Debug Information from a Service

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Remediation Validation, API Security, Service Control |
| Lab page | [https://labex.io/labs/cybersecurity-remove-debug-information-from-a-service-737981](https://labex.io/labs/cybersecurity-remove-debug-information-from-a-service-737981) |

> Remove internal diagnostics from a running service while preserving status, health, and notification delivery.

## Steps

1. Introduction
2. Repair the Notification Service *(checked)*
3. Summary

---

## 1. Introduction

DeskLite Notify delivers ticket notifications. Its status endpoint currently exposes internal development information to readers who only need a service status. Your team needs that disclosure removed without losing notification access.

Apply the request, configuration, and restart skills from Your First DevSecOps Lab. This is an independent environment: no files or changes carry over from that lab. You do not need to edit application code or manage processes yourself.

## 2. Repair the Notification Service

### Current Situation

DeskLite Notify is running with development diagnostics enabled. Status readers should receive useful service information without internal implementation details. The service uses the same Boolean configuration format and prepared restart entry as the guided lab.

### Scope

Work in `/home/labex/project/notify`. You may edit `service.conf`. Use `bash restart.sh` from that directory to apply saved configuration. Keep the application and restart script unchanged.

The service provides these endpoints:

| URL | Intended response |
| --- | --- |
| `http://127.0.0.1:8081/status` | Service name and running status |
| `http://127.0.0.1:8081/health` | Basic health result |
| `http://127.0.0.1:8081/notifications` | The prepared notification data |

You can read each with `curl` or `curl -i`, as in the guided lab. The current status body identifies the exposed fields; the configuration comment identifies the related switch.

### Your Goal

DeskLite Notify must provide status, health, and the original notification data without exposing internal paths or development diagnostics. The saved configuration must preserve that behavior after a restart.

### Acceptance Criteria

- The status endpoint returns HTTP `200`, with the original `service` and `status` values and no internal diagnostics fields.
- The development diagnostics switch is disabled in the saved configuration and remains effective after a restart.
- Health and notification endpoints return HTTP `200` with their original content. Stopping or replacing the service is not a valid repair.

### Hints

<details>
<summary>Locate the disclosure</summary>

Request the status URL and separate useful public fields from internal details. A successful HTTP code alone does not establish that a response is safe.

</details>

<details>
<summary>Connect the response to configuration</summary>

Read the comment in `service.conf`. This service reads that setting when it starts; saving a file does not update the already running process.

</details>

<details>
<summary>Check the whole outcome</summary>

Use the prepared restart entry, then compare status, health, and notification responses with their intended roles.

</details>

*This step is checked by the lab.*

## 3. Summary

You repaired development diagnostics in a second service, confirmed the saved configuration survived a restart, and preserved health and notification access. Completion is demonstrated by the actual service state.

Use the same habit for future changes: identify the intended audience, remove unnecessary information at its source, and test both the security boundary and the feature users rely on.

