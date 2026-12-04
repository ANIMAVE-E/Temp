# Prove the Port Is Reachable

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, File Creation |
| Lab page | [https://labex.io/labs/linux-prove-the-port-is-reachable-664887](https://labex.io/labs/linux-prove-the-port-is-reachable-664887) |

> Use a lightweight connectivity check to choose the reachable local endpoint for a release gate.

## Steps

1. Introduction
2. Prove the Port Is Reachable *(checked)*
3. Summary

---

## 1. Introduction

A release gate has two candidate local endpoints, but only one is accepting connections. The next validation step should use the endpoint that is actually reachable from this machine.

Your job is to leave the release gate file pointing at an endpoint that responds from this machine right now.

## 2. Prove the Port Is Reachable

The release gate should not continue with an endpoint just because it appears in a handoff. It needs the endpoint that actually accepts a connection from the current machine.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

`candidate-endpoints/` contains two candidate URL files.

One candidate points to a reachable local port; the other does not.

### Scope

- Candidate files: `candidate-endpoints/*.url`
- Gate file to create: `release-gate/reachable-endpoint.txt`
- Local endpoint family: `127.0.0.1` URLs from the candidate files
- Suggested tool: `curl`

### Your Goal

The release gate should point to the candidate endpoint that is reachable from this machine.

When you are finished, `release-gate/reachable-endpoint.txt` must contain the reachable candidate URL, and that selected URL must return the release probe readiness response.

### Acceptance Criteria

- The gate file exists and contains the reachable candidate URL.
- The selected URL responds from this machine.
- The response contains the release probe readiness lines.

### Hints

<details>
<summary>How can I test a URL without saving output?</summary>

`curl --connect-timeout 2 -fsS -o /dev/null URL` is a quick way to test whether a URL can be reached successfully.

</details>

<details>
<summary>What should I put in the gate file?</summary>

Use the candidate URL that succeeds. The gate file should contain the URL, not a sentence about the test.

</details>

*This step is checked by the lab.*

## 3. Summary

You tested candidate local endpoints, identified the one that accepts connections, and placed the reachable URL into a release gate file. This is a practical connectivity check before a script or deployment step depends on an endpoint.

