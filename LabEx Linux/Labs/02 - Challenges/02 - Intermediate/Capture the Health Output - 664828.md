# Capture the Health Output

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Execution, Output Redirection |
| Lab page | [https://labex.io/labs/linux-capture-the-health-output-664828](https://labex.io/labs/linux-capture-the-health-output-664828) |

> Run a local health check command and save its output for a handoff script.

## Steps

1. Introduction
2. Save the Health Check Output *(checked)*
3. Summary

---

## 1. Introduction

A release coordinator needs the current health check output saved as a handoff artifact. The health check command already exists, but the downstream process reads a file instead of running the command itself.

Your task is to run the provided health check, capture its output, and place it at the expected path. Success means the handoff file contains the current command output and the health check tool remains available.

## 2. Save the Health Check Output

You are preparing a small release handoff. The health check command is ready, but the next process expects its output in a file.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The command is `ops-tools/check-health`. The handoff file should be `release-handoff/health-output.txt`.

### Scope

Only these paths are in scope:

- `ops-tools/check-health`
- `release-handoff/health-output.txt`

### Your Goal

Provide the downstream release process with a saved copy of the health check output.

When you are finished, `release-handoff/health-output.txt` must contain the output produced by `ops-tools/check-health`:

```text
service=thumbnail-worker
status=healthy
queue_depth=0
ready_for_release=yes
```

The health check command must still exist and remain executable.

### Acceptance Criteria

- `release-handoff/health-output.txt` exists as a regular file.
- The handoff file contains the output from `ops-tools/check-health`.
- The health check command still exists and remains executable.

### Hints

<details>
<summary>How do I run a command from the project workspace?</summary>

From `/home/labex/project`, use the path `ops-tools/check-health`.

</details>

<details>
<summary>How can I save command output into a file?</summary>

The `>` operator writes the output of a command into a file. Run the command first without `>` if you want to see the output before saving it.

</details>

*This step is checked by the lab.*

## 3. Summary

You ran a local health check command, captured its output into the expected handoff file, and kept the original tool available for later operators.

