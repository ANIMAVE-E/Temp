# Run the Export in Background

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Detached Command Execution, File Metadata |
| Lab page | [https://labex.io/labs/linux-run-the-export-in-background-664903](https://labex.io/labs/linux-run-the-export-in-background-664903) |

> Start a prepared export job in the background and let it write its result files.

## Steps

1. Introduction
2. Start the Daily Export in the Background *(checked)*
3. Summary

---

## 1. Introduction

A daily export needs to run before a handoff can continue. The export takes a few seconds, so the operator wants it started in the background while the terminal remains usable.

Your task is to leave the export output directory with the result files produced by the prepared background job. This challenge is about starting a background job, not collecting it with `wait`.

## 2. Start the Daily Export in the Background

You are preparing a handoff that needs a short export result. The export command is already provided.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The export command is `exports/run-daily-export.sh`.

The export should write result files under `exports/output`.

### Scope

Only these paths are in scope:

- `exports/run-daily-export.sh`
- `exports/output`

### Your Goal

The daily export output should be ready for handoff.

When you are finished, `exports/output` must contain the result files produced by `exports/run-daily-export.sh`, including `daily-export.csv` and `export.done`. The export script must remain unchanged and executable; do not create the result files by hand.

### Acceptance Criteria

- `exports/output/daily-export.csv` exists.
- `exports/output/export.done` exists.
- The export completion file contains `status=complete`.
- The export script remains available and executable.

### Hints

<details>
<summary>How do I start a command in the background?</summary>

Add `&` at the end of a command. The shell starts the command and returns control to your terminal.

</details>

<details>
<summary>What should I do after starting it?</summary>

Give the short export a few seconds, then inspect the expected output files.

</details>

*This step is checked by the lab.*

## 3. Summary

You started a prepared export command in the background and confirmed that it wrote its output files.

