# Fix the Config Typo

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, File Viewing |
| Lab page | [https://labex.io/labs/linux-fix-the-config-typo-664863](https://labex.io/labs/linux-fix-the-config-typo-664863) |

> Correct one misspelled config key so a validator can read the client retry setting.

## Steps

1. Introduction
2. Fix the Client Config Typo *(checked)*
3. Summary

---

## 1. Introduction

A client validator cannot read one setting because the config key is misspelled. The values are correct, but the key name must match what the validator expects.

Your task is to fix the single misspelled key in the config file. Preserve the other settings because they already describe the correct client handoff.

## 2. Fix the Client Config Typo

You are handling a small client config that is almost correct. One key is misspelled, so the validator cannot read the retry setting.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The config file is `client-check/client.conf`.

### Scope

Only these paths are in scope:

- `client-check/client.conf`
- Expected keys: `client`, `channel`, `retries`

### Your Goal

Leave the client config with the expected key names and the original values.

When you are finished, `client-check/client.conf` must contain exactly these lines:

```text
client=northwind
channel=stable
retries=3
```

The misspelled key `retreis` must no longer appear.

### Acceptance Criteria

- `client-check/client.conf` exists as a regular file.
- The retry setting uses the key name expected by the validator.
- The misspelled key is no longer present.
- The client, channel, and retry values remain unchanged.

### Hints

<details>
<summary>What kind of problem should I look for?</summary>

Compare the expected key names in `Scope` with the key names in the config file. One key has its letters in the wrong order.

</details>

<details>
<summary>How can I fix this small file?</summary>

The file has only three lines. You can carefully rewrite it with the same values and the corrected key name.

</details>

*This step is checked by the lab.*

## 3. Summary

You compared expected config keys with the current file, corrected one misspelled key, and preserved the existing config values.

