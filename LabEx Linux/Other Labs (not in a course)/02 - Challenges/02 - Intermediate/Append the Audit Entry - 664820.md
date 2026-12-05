# Append the Audit Entry

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, File Viewing |
| Lab page | [https://labex.io/labs/linux-append-the-audit-entry-664820](https://labex.io/labs/linux-append-the-audit-entry-664820) |

> Append a required audit entry to an existing log without replacing earlier entries.

## Steps

1. Introduction
2. Append the Audit Log Entry *(checked)*
3. Summary

---

## 1. Introduction

An audit log already has two entries from earlier handoff checks. A reviewer needs one more entry added to the end of the same file, without losing the earlier audit history.

Your task is to append the required entry to the existing log. This challenge focuses on `>>`, which adds output to the end of a file instead of replacing the file.

## 2. Append the Audit Log Entry

You are updating an audit handoff log. The log already has earlier checkpoint entries, and the reviewer needs the new checkpoint added after them.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The existing log is `audit-handoff/audit.log`. The new checkpoint must be added after the existing entries.

### Scope

Only these paths are in scope:

- `audit-handoff/audit.log`
- Required new entry: `CHECKPOINT_003_CONFIRMED`
- The audit log is ordered; add the new entry at the end without removing older entries.

### Your Goal

Leave the audit log with the new checkpoint added after the existing entries.

When you are finished, `audit-handoff/audit.log` must contain these lines in this order:

```text
CHECKPOINT_001_RECEIVED
CHECKPOINT_002_REVIEWED
CHECKPOINT_003_CONFIRMED
```

The first two entries must remain, and `CHECKPOINT_003_CONFIRMED` should appear exactly once at the end.

### Acceptance Criteria

- `audit-handoff/audit.log` still contains the original two entries.
- The new audit entry appears after the existing entries.
- The log does not contain duplicate copies of the new entry.

### Hints

<details>
<summary>How do I append output instead of replacing the file?</summary>

The `>>` operator sends command output to the end of a file. It is different from `>`, which replaces the file content.

</details>

<details>
<summary>How do I check that the old entries survived?</summary>

Display `audit-handoff/audit.log` after appending the new entry. The old entries should still appear before the new one.

</details>

*This step is checked by the lab.*

## 3. Summary

You used `>>` redirection to append a new audit entry to the end of an existing log without overwriting the earlier entries.

