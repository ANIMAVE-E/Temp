# Prepare the Maintenance Script

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, Command Execution, Output Redirection |
| Lab page | [https://labex.io/labs/linux-prepare-the-maintenance-script-664883](https://labex.io/labs/linux-prepare-the-maintenance-script-664883) |

> Make a prepared maintenance script executable and capture its first successful output.

## Steps

1. Introduction
2. Enable and Run the Maintenance Script *(checked)*
3. Summary

---

## 1. Introduction

A maintenance script is ready for a worker handoff, but it cannot be run directly yet. The next team needs the script made executable and the first successful output saved for pickup.

Your task is to leave the maintenance handoff with a directly runnable script and its first successful output, without editing the script content.

## 2. Enable and Run the Maintenance Script

You are preparing a maintenance handoff. The script already has the right content, but it is not directly runnable yet.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared script is `maintenance/prepare-cache.sh`. The successful output should be saved to `maintenance-pickup/first-run.out`.

### Scope

Only these paths are in scope:

- `maintenance/prepare-cache.sh`
- `maintenance-pickup`

### Your Goal

The maintenance handoff should be ready for pickup.

When you are finished, `maintenance/prepare-cache.sh` must be directly executable, and `maintenance-pickup/first-run.out` must contain the script's successful output. The script content must stay unchanged.

### Acceptance Criteria

- `maintenance/prepare-cache.sh` is executable.
- `maintenance-pickup/first-run.out` exists.
- The pickup output contains the successful maintenance result.
- The prepared script content remains unchanged.

### Hints

<details>
<summary>How can I make a script executable?</summary>

Use `chmod` to add the executable bit to the script.

</details>

<details>
<summary>How can I save command output?</summary>

Use `>` to redirect a command's standard output into a file.

</details>

*This step is checked by the lab.*

## 3. Summary

You made a prepared maintenance script executable and captured its first successful output for handoff.

