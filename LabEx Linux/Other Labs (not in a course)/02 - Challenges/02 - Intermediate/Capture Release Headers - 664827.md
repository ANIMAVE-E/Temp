# Capture Release Headers

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Output Redirection |
| Lab page | [https://labex.io/labs/linux-capture-release-headers-664827](https://labex.io/labs/linux-capture-release-headers-664827) |

> Capture HTTP headers from a local release endpoint as a small deployment validation artifact.

## Steps

1. Introduction
2. Capture Release Headers *(checked)*
3. Summary

---

## 1. Introduction

A release endpoint is ready, but the deployment checklist needs its response headers captured before the artifact is downloaded. Headers are often enough to confirm the service, release channel, and artifact identity without saving the full response body.

Your job is to leave the validation artifact containing the response headers from the live release endpoint.

## 2. Capture Release Headers

The release team wants the endpoint headers saved before anyone downloads the artifact. The service is already running locally; your task is to capture the right evidence from it.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The endpoint is `http://127.0.0.1:18157/release`.

The local endpoint is already running.

The response body is not needed for this handoff.

### Scope

- Endpoint: `http://127.0.0.1:18157/release`
- Output file: `release-headers/headers.txt`
- Suggested client: `curl`
- Relevant evidence: response status and release headers

### Your Goal

The release header artifact should identify the live endpoint response.

When you are finished, `release-headers/headers.txt` must contain an HTTP success status plus the release channel, artifact ID, and validation mode headers from `http://127.0.0.1:18157/release`. The endpoint must still return those headers when checked again.

### Acceptance Criteria

- The header file exists at the requested path.
- The saved file includes an HTTP success status.
- The saved file includes the release channel, artifact ID, and validation mode headers from the endpoint.
- The endpoint still responds with the same headers when checked again.

### Hints

<details>
<summary>How can I request headers only?</summary>

`curl -I URL` asks for response headers without downloading the response body.

</details>

<details>
<summary>How can I save curl output?</summary>

Use curl's output option or shell redirection to write the header output to the requested file.

</details>

*This step is checked by the lab.*

## 3. Summary

You captured HTTP response headers from a local release endpoint and saved them as a deployment validation artifact. This gives the next release step enough evidence to identify the endpoint without downloading the artifact body yet.

