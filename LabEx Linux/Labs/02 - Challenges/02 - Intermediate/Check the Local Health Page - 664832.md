# Check the Local Health Page

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Output Redirection |
| Lab page | [https://labex.io/labs/linux-check-the-local-health-page-664832](https://labex.io/labs/linux-check-the-local-health-page-664832) |

> Use curl to validate a prepared local HTTP health page and save the response.

## Steps

1. Introduction
2. Capture the Local Health Response *(checked)*
3. Summary

---

## 1. Introduction

A local application exposes a small health page on the machine. Before the next validation step can continue, the health response needs to be captured as a handoff artifact.

Your task is to leave the expected capture file with the response from the prepared local health page. The service is already running; do not change the server.

## 2. Capture the Local Health Response

You are validating a local application health page. The health endpoint is already running on the same machine.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The response should be saved to `health-capture/health.txt`.

The local health URL is `http://127.0.0.1:18080/health.txt`.

### Scope

Only these items are in scope:

- `health-capture`
- local health URL: `http://127.0.0.1:18080/health.txt`

### Your Goal

The local health response should be captured for the next validation step.

When you are finished, `health-capture/health.txt` must contain the response from `http://127.0.0.1:18080/health.txt`, including the healthy status and service name. The local HTTP server must remain reachable.

### Acceptance Criteria

- `health-capture/health.txt` exists.
- The saved response contains `status=ok`.
- The saved response contains `service=local-health`.
- The local health page remains reachable.

### Hints

<details>
<summary>How can I request a URL from the terminal?</summary>

Use `curl` followed by the URL.

</details>

<details>
<summary>How can I save the response to a file?</summary>

Use `curl -o output-file URL`.

</details>

*This step is checked by the lab.*

## 3. Summary

You used `curl` to request a local HTTP health page and saved the response as a validation artifact.

