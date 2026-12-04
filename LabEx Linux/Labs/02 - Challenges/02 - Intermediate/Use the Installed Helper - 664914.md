# Use the Installed Helper

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Listing, Output Redirection |
| Lab page | [https://labex.io/labs/linux-use-the-installed-helper-664914](https://labex.io/labs/linux-use-the-installed-helper-664914) |

> Use an installed helper tool to turn a support directory into machine-readable JSON output.

## Steps

1. Introduction
2. Use the Installed Helper *(checked)*
3. Summary

---

## 1. Introduction

The helper command is installed and ready. Now the support handoff needs a machine-readable inventory of a small application directory, not a plain text tree.

Your job is to leave the prepared output folder with a valid JSON inventory of the application directory.

## 2. Use the Installed Helper

The support team wants to feed the application directory inventory into another tool. A plain visual tree is useful for people, but this handoff needs JSON.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `helper-json`.

The `tree` helper is already installed.

### Scope

- Source directory: `helper-json/app`
- Required output: `helper-json/output/app-inventory.json`
- Helper command: `tree`
- Output format: JSON

### Your Goal

The helper-json workspace should contain a machine-readable app inventory.

When you are finished, `helper-json/output/app-inventory.json` must be valid JSON for the `app` directory and must include the prepared `config/service.conf` and `data/customers.csv` files.

### Acceptance Criteria

- `output/app-inventory.json` exists.
- The file contains valid JSON produced for the `app` directory.
- The JSON inventory includes `config/service.conf` and `data/customers.csv`.

### Hints

<details>
<summary>How can tree output JSON?</summary>

Run `tree --help` and look for the option that enables JSON output.

</details>

<details>
<summary>How can I save the JSON?</summary>

Use shell redirection or another output method to write the command output to the required file path.

</details>

*This step is checked by the lab.*

## 3. Summary

You used an installed helper command to generate a machine-readable JSON inventory of a support directory. This turns a visual inspection tool into data that another workflow can consume.

