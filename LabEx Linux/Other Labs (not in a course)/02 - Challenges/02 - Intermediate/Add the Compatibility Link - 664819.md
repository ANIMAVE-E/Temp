# Add the Compatibility Link

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Filesystem Links, File Metadata |
| Lab page | [https://labex.io/labs/linux-add-the-compatibility-link-664819](https://labex.io/labs/linux-add-the-compatibility-link-664819) |

> Create a symbolic link so an older support script can read the current config path.

## Steps

1. Introduction
2. Add the Compatibility Link *(checked)*
3. Summary

---

## 1. Introduction

Older scripts sometimes expect a path that has since been replaced by a newer directory layout. A symbolic link can keep the old path working without copying or moving the real files.

In this challenge, a support script still looks for a legacy config directory. Your job is to leave the legacy path connected to the current config directory with a symbolic link so the old script can read the current config.

## 2. Add the Compatibility Link

The service config has a current location, but an older support script still reads the legacy location. The handoff asks for a compatibility link, not a duplicate copy.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The current config directory exists at `compat-link/current/service-config`.

The legacy parent directory exists at `compat-link/legacy`.

The legacy config path does not work yet.

### Scope

- Current config directory: `compat-link/current/service-config`
- Required legacy path: `compat-link/legacy/service-config`
- Check script: `compat-link/check-legacy-config.sh`
- Useful commands: `ls`, `cat`, `ln`, `readlink`

### Your Goal

The legacy config path should work without duplicating the current config.

When you are finished, `compat-link/legacy/service-config` must be a symbolic link that resolves to `compat-link/current/service-config`, the current config directory must remain in place, and `compat-link/check-legacy-config.sh` must pass.

### Acceptance Criteria

- `compat-link/legacy/service-config` is a symbolic link.
- The symbolic link resolves to `compat-link/current/service-config`.
- The legacy check script prints a successful result.
- The current config file remains in the current directory.

### Hints

<details>
<summary>What kind of link is expected?</summary>

Use a symbolic link so the legacy path points to the current directory without copying its files.

</details>

<details>
<summary>How can I inspect a symbolic link?</summary>

`ls -l` shows the link target, and `readlink -f PATH` resolves the final target path.

</details>

*This step is checked by the lab.*

## 3. Summary

You created a symbolic link that lets an older support script use a legacy config path while the real current config directory stays in place.

