# Fill the Repeated Path

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Creation, File Creation |
| Lab page | [https://labex.io/labs/linux-fill-the-repeated-path-664852](https://labex.io/labs/linux-fill-the-repeated-path-664852) |

> Prepare two handoff files under the same repeated release path.

## Steps

1. Introduction
2. Prepare the Repeated Release Path *(checked)*
3. Summary

---

## 1. Introduction

A release handoff needs two small files placed in the same nested folder. The folder path appears more than once, so typing it repeatedly increases the chance of putting one file in the wrong place.

Your task is to prepare the target folder and create both required files under that same path. The suggested approach is to keep the repeated path in a shell variable while you work.

## 2. Prepare the Repeated Release Path

You are preparing a release handoff that uses one nested target folder for more than one file. Both files must be placed under the same target folder.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The root folder `release-packages` already exists.

### Scope

Only these paths are in scope:

- `release-packages/northwind-api/release.txt`
- `release-packages/northwind-api/owner.txt`
- Required `release.txt` content: `release=2026.06.09`
- Required `owner.txt` content: `owner=platform`

### Your Goal

Leave the release handoff with both required files in the same target folder.

When you are finished:

- `release-packages/northwind-api/release.txt` must contain exactly `release=2026.06.09`.
- `release-packages/northwind-api/owner.txt` must contain exactly `owner=platform`.

### Acceptance Criteria

- `release-packages/northwind-api` exists as a directory.
- `release-packages/northwind-api/release.txt` exists and contains the required release value.
- `release-packages/northwind-api/owner.txt` exists and contains the required owner value.

### Hints

<details>
<summary>How can I avoid typing the same path again and again?</summary>

You can store a path in a shell variable such as `TARGET_DIR=some/path`, then reuse it as `$TARGET_DIR`.

</details>

<details>
<summary>Does this path need quoting?</summary>

The target path in this challenge has no spaces, so you can focus on setting and reusing the variable.

</details>

*This step is checked by the lab.*

## 3. Summary

You used one shell variable to reuse a repeated target path, created a nested release folder, and placed two handoff files in the same location.

