# Check the Tool Option

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Help, Disk Usage Analysis |
| Lab page | [https://labex.io/labs/linux-check-the-tool-option-664833](https://labex.io/labs/linux-check-the-tool-option-664833) |

> Use command help to choose the option that makes a prepared size check produce one summary line.

## Steps

1. Introduction
2. Check the Tool Option *(checked)*
3. Summary

---

## 1. Introduction

A support script uses `du` to measure a workspace, but the current configuration does not say how to produce a single summary line. Without the right option, the output is too noisy for the next tool to consume.

Your job is to leave the prepared size check configured so it produces one summary line for the target directory.

## 2. Check the Tool Option

The support team needs one total size line for a workspace. The prepared script is ready, but it needs the `du` option that summarizes the target directory instead of listing every child path.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `tool-option`.

`size-option.env` has an empty `DU_SUMMARY_OPTION` setting.

`run-size-check.sh` uses that setting to create `output/workspace-size.txt`.

### Scope

- Command to inspect: `du`
- Configuration file: `tool-option/size-option.env`
- Prepared script: `tool-option/run-size-check.sh`
- Target directory: `tool-option/workspace`
- Expected output: `tool-option/output/workspace-size.txt`

### Your Goal

The tool-option workspace should contain a one-line size artifact for the workspace directory.

When you are finished, `tool-option/size-option.env` must contain a `du` option that produces a single summary line, and `tool-option/output/workspace-size.txt` must contain exactly one size line for `tool-option/workspace`.

### Acceptance Criteria

- `size-option.env` contains a `du` option that produces one summary line.
- `run-size-check.sh` completes successfully.
- `output/workspace-size.txt` contains exactly one line for the workspace directory.

### Hints

<details>
<summary>Where should I look?</summary>

Run `du --help` and look for an option described with the word summarize.

</details>

<details>
<summary>What does success look like?</summary>

The output file should contain one line with a size number and the workspace directory path.

</details>

*This step is checked by the lab.*

## 3. Summary

You used command help to choose the `du` summary option, configured a prepared script, and generated a one-line workspace size artifact.

