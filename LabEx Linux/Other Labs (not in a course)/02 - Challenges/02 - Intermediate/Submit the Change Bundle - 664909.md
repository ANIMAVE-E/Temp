# Submit the Change Bundle

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modification, Text Stream Editing, Command Execution |
| Lab page | [https://labex.io/labs/linux-submit-the-change-bundle-664909](https://labex.io/labs/linux-submit-the-change-bundle-664909) |

> Update a small release config and run the prepared checker to create the change bundle.

## Steps

1. Introduction
2. Submit the Release Change Bundle *(checked)*
3. Summary

---

## 1. Introduction

A release desk accepts a change only after a small config is updated and a prepared checker creates a bundle. The checker is already available, so this is not a scripting task.

Your task is to inspect the config, update the channel value, and run the checker to generate the expected bundle. Success means the config is ready and the bundle file exists for the release desk.

## 2. Submit the Release Change Bundle

You are preparing a small release change for the release desk. The config is almost ready, but the channel value must be `stable` before the checker can create the bundle.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The config file is `release-change/app.conf`.

The prepared checker is `release-tools/submit-change-bundle`.

### Scope

Only these paths are in scope:

- `release-change/app.conf`
- `release-tools/submit-change-bundle`
- `change-bundle/submission.txt`

### Your Goal

Leave the release change ready for the release desk with both the corrected config and the validated bundle.

When you are finished:

- `release-change/app.conf` must contain `app=checkout`, `channel=stable`, and `retries=2`.
- `change-bundle/submission.txt` must exist with the checker-generated bundle content.
- `release-tools/submit-change-bundle` must still exist and remain executable.

### Acceptance Criteria

- `release-change/app.conf` contains the required app, channel, and retries values.
- The old beta channel value is gone.
- `release-tools/submit-change-bundle` still exists and is executable.
- `change-bundle/submission.txt` exists and contains the validated bundle output.

### Hints

<details>
<summary>What should I change?</summary>

Compare the current config with the required values in the step. Only one value needs to change.

</details>

<details>
<summary>How should I run the checker?</summary>

From `/home/labex/project`, run the prepared checker: `release-tools/submit-change-bundle`.

</details>

*This step is checked by the lab.*

## 3. Summary

You updated one config value, ran a prepared checker, and produced the validated bundle expected by the release handoff.

