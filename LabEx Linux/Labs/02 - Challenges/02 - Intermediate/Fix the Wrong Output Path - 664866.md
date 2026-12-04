# Fix the Wrong Output Path

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Environment Variables, Text Stream Editing |
| Lab page | [https://labex.io/labs/linux-fix-the-wrong-output-path-664866](https://labex.io/labs/linux-fix-the-wrong-output-path-664866) |

> Correct a script environment setting so the export lands in the active handoff directory.

## Steps

1. Introduction
2. Fix the Wrong Output Path *(checked)*
3. Summary

---

## 1. Introduction

Operational scripts often read paths from small environment files. When a path points to an old directory, the script may appear to run successfully while the next workflow still cannot find the expected output.

In this challenge, a daily export script is writing to the wrong place. The expected result is an export configuration that targets the active handoff directory and a fresh output file where the downstream workflow expects it.

## 2. Fix the Wrong Output Path

The daily export script runs, but the downstream handoff does not see the export in the active directory. The likely problem is in the small environment file that the script sources before it writes the result.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The export script is `export-path/scripts/run-export.sh`, and it reads `export-path/scripts/export.env` before writing its result.

The active handoff directory is `export-path/handoff/current`. The expected export file name is `daily-summary.txt`.

### Scope

- Script: `export-path/scripts/run-export.sh`
- Environment file: `export-path/scripts/export.env`
- Active output directory: `export-path/handoff/current`
- Useful commands: `cat`, `grep`, text editor, `sed`, `bash`, `ls`

### Your Goal

The daily export should land in the active handoff directory.

When you are finished, `EXPORT_DIR` in `export-path/scripts/export.env` must point to `export-path/handoff/current`, and `export-path/handoff/current/daily-summary.txt` must exist with `status=ready` and `records=42`.

### Acceptance Criteria

- `EXPORT_DIR` in `export.env` points to `export-path/handoff/current`.
- `export-path/handoff/current/daily-summary.txt` exists.
- The active export file contains `status=ready` and `records=42`.

### Hints

<details>
<summary>How can I find the path setting?</summary>

Look for the variable the script uses as the directory before it writes the export file.

</details>

<details>
<summary>How can I confirm the fix?</summary>

Run the script after editing the environment file, then list or read the active handoff directory.

</details>

*This step is checked by the lab.*

## 3. Summary

You traced a script output location through an environment file, corrected the active handoff path, reran the export, and confirmed the downstream directory received the expected file.

