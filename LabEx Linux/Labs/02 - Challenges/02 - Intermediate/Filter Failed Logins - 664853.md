# Filter Failed Logins

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Pattern Searching, Output Redirection |
| Lab page | [https://labex.io/labs/linux-filter-failed-logins-664853](https://labex.io/labs/linux-filter-failed-logins-664853) |

> Filter failed login events into the file consumed by a security review script.

## Steps

1. Introduction
2. Prepare the Failed Login Input *(checked)*
3. Summary

---

## 1. Introduction

A security teammate needs a small input file that contains only failed login events. The raw event log also contains successful logins, so sending the whole file would create noise for the review script.

Your task is to inspect the event log, filter the failed events, and place the filtered result where the review script expects it. Success means the handoff file contains the failed events from the source log and excludes unrelated events.

## 2. Prepare the Failed Login Input

You are helping prepare a focused security review input. The source log is small, but it mixes successful and failed login events.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The raw log is `auth-review/login-events.log`. The security script will read `security-input/failed-logins.log`.

### Scope

Only these paths are in scope:

- `auth-review/login-events.log`
- `security-input/failed-logins.log`

Each event line has a `status=` field. Failed login events are marked with `status=failed`.

### Your Goal

Provide the security review script with a filtered login-event file that contains only failed login events.

When you are finished, the filtered file must exist at this exact path:

```text
/home/labex/project/security-input/failed-logins.log
```

It must contain every source log line marked `status=failed` and no lines marked `status=ok`.
The original source log must remain available.

### Acceptance Criteria

- `security-input/failed-logins.log` exists as a regular file.
- The handoff file contains every event line marked `status=failed` in the source log.
- The handoff file does not contain successful login events.
- `auth-review/login-events.log` remains available.

### Hints

<details>
<summary>How can I identify the failed events?</summary>

Search the log for the token `status=failed`.

</details>

<details>
<summary>How can I quickly count filtered output?</summary>

A pipe sends the output of one command into another command. For example, filtered lines can be sent into `wc -l` to count them.

</details>

*This step is checked by the lab.*

## 3. Summary

You filtered a mixed login event log, used a pipe to count matching lines, and created a focused security input file for the next review step.

