# Change the Release Channel

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Stream Editing, File Viewing |
| Lab page | [https://labex.io/labs/linux-change-the-release-channel-664829](https://labex.io/labs/linux-change-the-release-channel-664829) |

> Update one release channel setting in a small config while preserving the other settings.

## Steps

1. Introduction
2. Change the Release Channel *(checked)*
3. Summary

---

## 1. Introduction

A release configuration file is almost ready, but one setting still points to the wrong channel. The release runner will read the config exactly as written.

Your task is to update only the release channel value. Preserve the other settings because they describe the same release job.

## 2. Change the Release Channel

You are preparing a release config for the next runner. The file already has the right app and retry count, but the channel setting needs to be `stable`.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The config file is `release-config/release.conf`.

### Scope

Only these paths are in scope:

- `release-config/release.conf`
- Required channel setting: `channel=stable`
- Keep the existing `app` and `retries` settings unchanged.

### Your Goal

Leave the release config with the stable channel while preserving the existing app and retry settings.

When you are finished, `release-config/release.conf` must contain exactly these lines:

```text
app=checkout
channel=stable
retries=2
```

### Acceptance Criteria

- `release-config/release.conf` exists as a regular file.
- `release.conf` uses `channel=stable`.
- The `app` and `retries` settings remain unchanged.

### Hints

<details>
<summary>How should I update this small config?</summary>

The file has only three lines. You can rewrite the file carefully with the same three keys and the corrected channel value.

</details>

<details>
<summary>What should I check afterward?</summary>

Display the config after updating it. Make sure the channel changed and the other two lines still match the original job.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a small release config, changed one setting to the requested channel, and preserved the other config values.

