# Pack the Support Logs

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Directory Navigation |
| Lab page | [https://labex.io/labs/linux-pack-the-support-logs-664882](https://labex.io/labs/linux-pack-the-support-logs-664882) |

> Archive selected support logs into a single tar handoff file.

## Steps

1. Introduction
2. Pack the Support Logs *(checked)*
3. Summary

---

## 1. Introduction

A support handoff needs two selected log files packed into one archive. The workspace also contains extra files that should not be included in this first handoff.

Your job is to leave a tar archive that contains exactly the selected support logs named in the step.

## 2. Pack the Support Logs

The support team needs a small archive containing only the selected logs named below. Keep the bundle focused so the receiver does not need to filter unrelated debug output.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `support-pack`.

`logs/` contains the support logs.

One extra log file should stay out of this archive.

### Scope

- Source logs: `support-pack/logs/`
- Required archive: `support-pack/output/support-logs.tar`
- Tool: `tar`

### Your Goal

The support-pack output folder should contain a focused log archive.

When you are finished, `support-pack/output/support-logs.tar` must contain `logs/app.log` and `logs/error.log`, and it must not contain `logs/debug.log`.

### Acceptance Criteria

- `output/support-logs.tar` exists.
- The archive contains `logs/app.log` and `logs/error.log`.
- The archive does not contain `logs/debug.log`.

### Hints

<details>
<summary>How can I list archive contents?</summary>

`tar -tf ARCHIVE` lists files stored in a tar archive.

</details>

<details>
<summary>How can I keep paths clean?</summary>

Run `tar` from inside `support-pack` or use `-C` so the archive stores paths like `logs/app.log`.

</details>

*This step is checked by the lab.*

## 3. Summary

You created a focused support archive containing only the selected log files and confirmed its contents with `tar -tf`.

