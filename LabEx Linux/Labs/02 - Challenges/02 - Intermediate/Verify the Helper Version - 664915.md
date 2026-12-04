# Verify the Helper Version

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Lookup, Command Execution, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-verify-the-helper-version-664915](https://labex.io/labs/linux-verify-the-helper-version-664915) |

> Read an installed helper's version and use it to satisfy a prepared compatibility check.

## Steps

1. Introduction
2. Verify the Helper Version *(checked)*
3. Summary

---

## 1. Introduction

A helper command is installed, but a compatibility gate needs the exact version observed on this machine. Guessing the version or copying it from another system can make a support script reject the environment.

Your job is to leave the compatibility check configured with the helper version observed on this machine and its approval file generated.

## 2. Verify the Helper Version

The support gate has moved past installation. Now it needs proof that the installed helper version is the one this machine will actually run.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `helper-version`.

`tree` is installed.

`helper-version.env` has an empty `TREE_VERSION` setting.

`check-helper-version.sh` compares the configured version with the installed helper version.

### Scope

- Helper command: `tree`
- Version source: `tree --version`
- Configuration file: `helper-version/helper-version.env`
- Prepared check: `helper-version/check-helper-version.sh`
- Approval file: `helper-version/output/helper-approved.txt`

### Your Goal

The helper-version workspace should contain an accepted compatibility result.

When you are finished, `helper-version/helper-version.env` must contain the exact version reported by the installed `tree` command, and `helper-version/output/helper-approved.txt` must record the helper name, that same version, and `compatibility=accepted`.

### Acceptance Criteria

- `helper-version.env` contains the exact installed `tree` version.
- The prepared compatibility check completes successfully.
- `output/helper-approved.txt` records the helper name, version, and accepted compatibility result.

### Hints

<details>
<summary>Which part of the version output matters?</summary>

In output like `tree v2.0.2`, the version value for this config is `v2.0.2` without the command name.

</details>

<details>
<summary>How should the config line look?</summary>

Keep the existing variable name and place the observed version after the equals sign.

</details>

*This step is checked by the lab.*

## 3. Summary

You read an installed helper's version, configured a compatibility check with that observed value, and generated an approval file for the support handoff.

