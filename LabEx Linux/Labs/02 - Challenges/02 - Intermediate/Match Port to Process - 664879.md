# Match Port to Process

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 12 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Network Connection Inspection, Process Inspection, File Copying |
| Lab page | [https://labex.io/labs/linux-match-port-to-process-664879](https://labex.io/labs/linux-match-port-to-process-664879) |

> Use ss and process details to match a listening local port to the process that owns it.

## Steps

1. Introduction
2. Match the Listening Port to Its Process *(checked)*
3. Summary

---

## 1. Introduction

A local validation service is listening on a known port. The next handoff needs to know which prepared process owns that port.

Your task is to leave the review folder with the process card for the service that owns the target listening port. Do not stop or restart the service.

## 2. Match the Listening Port to Its Process

You are reviewing a known local port. The port is listening, but the handoff needs the process card for the process that owns it.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

A local validation service is listening on TCP port `18153`. The process cards are in `process-cards`, and the review folder is `port-owner-review`.

### Scope

Only these items are in scope:

- `process-cards`
- `port-owner-review`
- the listening socket and process information for TCP port `18153`

### Your Goal

The port owner review should identify the process that owns TCP port `18153`.

When you are finished, `port-owner-review` must contain only the process card for the owner of the listening port. The original process cards must remain available, TCP port `18153` must remain listening, and the owning process must stay active.

### Acceptance Criteria

- The review folder contains the card for the process that owns the target port.
- Non-matching process cards are not copied.
- The original process cards remain available.
- The target port remains listening.
- The owning process remains active.

### Hints

<details>
<summary>How can I show process information with listening ports?</summary>

Use `ss -ltnp`. The `-p` option asks `ss` to include process details when available.

</details>

<details>
<summary>What if I see a PID instead of a clear process name?</summary>

Use `ps -p PID -o args=` with that PID to inspect the full command line.

</details>

*This step is checked by the lab.*

## 3. Summary

You connected a listening TCP port to its owning process and submitted the matching process card.

