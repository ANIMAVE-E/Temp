# Collect the Export Result

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 12 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Detached Command Execution, Terminal Job Control, File Copying |
| Lab page | [https://labex.io/labs/linux-collect-the-export-result-664843](https://labex.io/labs/linux-collect-the-export-result-664843) |

> Start a background export, wait for it to finish, and collect the produced result for pickup.

## Steps

1. Introduction
2. Wait for the Export and Collect the Result *(checked)*
3. Summary

---

## 1. Introduction

A short export is ready to run in the background, but this handoff also needs the finished result placed in a pickup folder. Starting the job is not enough; the result should only be collected after the export completes.

Your task is to leave the pickup folder with the finished export result. The result should be collected only after the prepared export job has completed.

## 2. Wait for the Export and Collect the Result

You are preparing a pickup folder for a monthly export. The export command is ready, but the result must be collected only after the background job finishes.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The export command is `monthly-export/run-export.sh`.

The generated result should be `monthly-export/output/monthly-summary.csv`. The pickup folder is `export-pickup`.

### Scope

Only these paths are in scope:

- `monthly-export`
- `export-pickup`

### Your Goal

The monthly export should be complete and ready for pickup.

When you are finished, `monthly-export/output/monthly-summary.csv` must exist, `monthly-export/output/export.complete` must show a completed export, and `export-pickup/monthly-summary.csv` must be an exact copy of the generated result.

### Acceptance Criteria

- The generated monthly summary exists in `monthly-export/output`.
- The pickup folder contains a copy of `monthly-summary.csv`.
- The pickup copy matches the generated result.
- The export completion marker exists and says `status=complete`.
- The export script remains available and executable.

### Hints

<details>
<summary>How can I see background jobs?</summary>

Use `jobs` in the same shell where you started the background command.

</details>

<details>
<summary>How can I wait for a background job?</summary>

If you started one background job, `wait` waits for it to finish before the shell continues.

</details>

*This step is checked by the lab.*

## 3. Summary

You started a background export, waited for it to finish, and collected the generated result into a pickup folder.

