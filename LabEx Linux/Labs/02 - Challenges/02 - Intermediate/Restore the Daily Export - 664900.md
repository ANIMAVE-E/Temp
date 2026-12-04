# Restore the Daily Export

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Stream Editing, Text Pattern Searching, Command Execution |
| Lab page | [https://labex.io/labs/linux-restore-the-daily-export-664900](https://labex.io/labs/linux-restore-the-daily-export-664900) |

> Fix a daily export script path and generate the expected export artifact.

## Steps

1. Introduction
2. Restore the Daily Export *(checked)*
3. Summary

---

## 1. Introduction

Operations handoffs often depend on small scripts that transform prepared data into an artifact for the next system. When a path changes, the script may start but fail before producing the export.

In this challenge, the daily export script points to an old input directory. The expected result is a working export script and a fresh CSV artifact that contains only the active accounts from the current input file.

## 2. Restore the Daily Export

The daily export did not produce the expected artifact. The input data exists, and the export script exists, but the last run failed because the script is looking in the wrong place.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The export script is `daily-export/run-daily-export.sh`, and the current input file is `daily-export/input/current/accounts.csv`.

The previous run wrote its error output to `daily-export/last-run.log`. The expected export artifact does not exist yet because the script still points at the old input location.

### Scope

- Script: `daily-export/run-daily-export.sh`
- Input file: `daily-export/input/current/accounts.csv`
- Output file: `daily-export/output/accounts-active.csv`
- Useful commands: `cat`, `grep`, `sed` or an editor, script execution

### Your Goal

The daily export should be restored so the next system can pick up the active account list.

When you are finished, `daily-export/run-daily-export.sh` must read `daily-export/input/current/accounts.csv`, and `daily-export/output/accounts-active.csv` must exist with the CSV header plus the active accounts only.

### Acceptance Criteria

- The export script reads from `daily-export/input/current/accounts.csv`.
- `daily-export/output/accounts-active.csv` exists.
- The export artifact contains the CSV header and active accounts.
- The export artifact does not include the suspended account.

### Hints

<details>
<summary>Where is the wrong path?</summary>

Compare the current input path in the step with the `INPUT=` line in the script.

</details>

<details>
<summary>How can I confirm the script is fixed?</summary>

Run the script directly, then inspect the output file in the `output` directory.

</details>

*This step is checked by the lab.*

## 3. Summary

You used failure evidence to repair a stale script path, reran the daily export, and confirmed the expected export artifact was generated.

