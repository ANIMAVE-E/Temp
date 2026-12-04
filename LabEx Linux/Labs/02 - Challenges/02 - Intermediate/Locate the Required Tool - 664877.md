# Locate the Required Tool

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Lookup, Environment Variables |
| Lab page | [https://labex.io/labs/linux-locate-the-required-tool-664877](https://labex.io/labs/linux-locate-the-required-tool-664877) |

> Find where a required command lives and configure a support script to use it.

## Steps

1. Introduction
2. Locate the Required Tool *(checked)*
3. Summary

---

## 1. Introduction

A support script is ready, but its configuration does not yet point to the command it needs. The script cannot run reliably until the required tool is located on this machine.

Your job is to leave the support script configured with a usable `tar` executable path and its normal output artifact created.

## 2. Locate the Required Tool

The support bundle script has been prepared, but it needs the full path to the `tar` command before it can package the log file. Your task is to locate the command and complete the configuration.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `tool-locator`.

`tool-path.env` has an empty `TOOL_PATH` setting.

`build-support-bundle.sh` reads `TOOL_PATH` and uses that command to create a support bundle.

### Scope

- Required command: `tar`
- Configuration file: `tool-locator/tool-path.env`
- Prepared script: `tool-locator/build-support-bundle.sh`
- Expected output: `tool-locator/output/support-bundle.tar`

### Your Goal

The tool locator workspace should be ready for support pickup.

When you are finished, `tool-locator/tool-path.env` must set `TOOL_PATH` to an executable `tar` command, and `tool-locator/output/support-bundle.tar` must exist with `app.log` inside it.

### Acceptance Criteria

- `tool-path.env` contains an executable path for the `tar` command.
- The prepared script runs successfully using that path.
- `output/support-bundle.tar` exists and contains `app.log`.

### Hints

<details>
<summary>How can I find a command path?</summary>

`command -v tar` asks the shell where it would find the `tar` command.

</details>

<details>
<summary>What format should the config use?</summary>

Keep the existing `TOOL_PATH=...` format and put the executable path after the equals sign.

</details>

*This step is checked by the lab.*

## 3. Summary

You located the full path to a required command, configured a support script to use it, and ran the script to create a small support bundle. This is a practical first step when a script asks for an executable path.

