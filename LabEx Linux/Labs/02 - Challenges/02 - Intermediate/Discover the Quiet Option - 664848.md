# Discover the Quiet Option

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Help, Text Pattern Searching, Environment Variables |
| Lab page | [https://labex.io/labs/linux-discover-the-quiet-option-664848](https://labex.io/labs/linux-discover-the-quiet-option-664848) |

> Use command help to find the option that lets a prepared check run quietly.

## Steps

1. Introduction
2. Discover the Quiet Option *(checked)*
3. Summary

---

## 1. Introduction

A release gate script uses `grep` to check whether a status file contains the ready line. The check should use grep only as a test, not print the matching status line into the gate output.

Your job is to leave the ready gate configured with a quiet grep match option and its normal result file created.

## 2. Discover the Quiet Option

The ready gate script already knows what status line to search for, but its option configuration is incomplete. You need to find the grep option that checks for a match quietly.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `quiet-option`.

`quiet-check.env` has an empty `GREP_QUIET_OPTION` setting.

`run-ready-gate.sh` reads that setting and creates the gate result only if grep finds `status=ready` quietly.

### Scope

- Command to inspect: `grep`
- Configuration file: `quiet-option/quiet-check.env`
- Prepared script: `quiet-option/run-ready-gate.sh`
- Expected output: `quiet-option/output/gate-result.txt`

### Your Goal

The quiet-option gate should be ready for handoff.

When you are finished, `quiet-option/quiet-check.env` must contain a grep option that suppresses normal match output, and `quiet-option/output/gate-result.txt` must contain `gate=ready`.

### Acceptance Criteria

- `quiet-check.env` contains a grep option that suppresses normal match output.
- The prepared gate script runs successfully.
- `output/gate-result.txt` contains `gate=ready`.

### Hints

<details>
<summary>Where should I look?</summary>

Run `grep --help` and look for an option described with words like quiet or silent.

</details>

<details>
<summary>How should the config line look?</summary>

Keep the existing variable name and place one grep option after the equals sign.

</details>

*This step is checked by the lab.*

## 3. Summary

You used command help to discover grep's quiet option, configured a prepared gate script, and ran it to create a ready result. This is the basic pattern for finding and applying command options without guessing.

