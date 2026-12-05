# Complete the Ops Handoff

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, Text Stream Editing, Archive Operations |
| Lab page | [https://labex.io/labs/linux-complete-the-ops-handoff-664844](https://labex.io/labs/linux-complete-the-ops-handoff-664844) |

> Repair a final ops handoff workflow so the pickup directory receives the expected artifacts.

## Steps

1. Introduction
2. Complete the Ops Handoff *(checked)*
3. Summary

---

## 1. Introduction

Final operations handoffs often fail for small, practical reasons: a script writes to a staging directory, a helper lost its executable bit, or the pickup folder never receives the expected artifact. The important work is to trace the prepared workflow, repair the blockers, and leave a concrete pickup package.

In this challenge, the handoff workflow is almost ready but blocked by a wrong output path and a non-executable check helper. The expected result is a pickup directory containing the status file and archive that the next operator needs.

## 2. Complete the Ops Handoff

The ops handoff workflow is present, but the pickup directory is still empty. The handoff request identifies the final pickup location, the workflow config, the readiness helper, and the closeout script.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The final pickup directory is `ops-handoff/out/pickup`. The workflow config is `ops-handoff/config/handoff.env`.

The readiness helper is `ops-handoff/bin/check-ready.sh`, and the closeout script is `ops-handoff/bin/close-handoff.sh`.

### Scope

- Config file: `ops-handoff/config/handoff.env`
- Helper script: `ops-handoff/bin/check-ready.sh`
- Closeout script: `ops-handoff/bin/close-handoff.sh`
- Pickup directory: `ops-handoff/out/pickup`
- Useful commands: `cat`, `ls`, `chmod`, text editor, `sed`, `tar`

### Your Goal

The ops handoff should be ready for pickup.

When you are finished, `HANDOFF_DIR` in `ops-handoff/config/handoff.env` must point to `ops-handoff/out/pickup`, `ops-handoff/bin/check-ready.sh` must be executable by its owner, and the pickup directory must contain `status.txt` with `handoff=ready` and `checks=passed` plus `handoff-bundle.tar.gz` containing `manifest.txt`.

### Acceptance Criteria

- `HANDOFF_DIR` in `handoff.env` points to `ops-handoff/out/pickup`.
- `check-ready.sh` is executable by the owner.
- `ops-handoff/out/pickup/status.txt` contains `handoff=ready` and `checks=passed`.
- `ops-handoff/out/pickup/handoff-bundle.tar.gz` contains `manifest.txt`.

### Hints

<details>
<summary>Where should I look first?</summary>

Compare the configured handoff directory with the final pickup directory named in the scope.

</details>

<details>
<summary>What if the closeout script cannot run the helper?</summary>

Check whether the helper script has executable permission before rerunning the closeout script.

</details>

*This step is checked by the lab.*

## 3. Summary

You completed an operations handoff by correcting the output directory, restoring helper execution, running the closeout workflow, and verifying the pickup artifacts.

