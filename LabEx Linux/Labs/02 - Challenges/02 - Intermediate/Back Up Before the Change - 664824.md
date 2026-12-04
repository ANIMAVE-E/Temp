# Back Up Before the Change

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Data Compression, Text Stream Editing |
| Lab page | [https://labex.io/labs/linux-back-up-before-the-change-664824](https://labex.io/labs/linux-back-up-before-the-change-664824) |

> Archive a config directory before enabling a requested feature flag.

## Steps

1. Introduction
2. Back Up Before the Change *(checked)*
3. Summary

---

## 1. Introduction

Risky changes are easier to recover from when the original config is captured first. A small archive can preserve the before state without blocking the change itself.

In this challenge, a service config needs a feature flag enabled, but the handoff requires a backup archive before the edit. Your job is to leave both the original state preserved in an archive and the current config updated.

## 2. Back Up Before the Change

The config directory is ready for a small feature flag change, but the release handoff requires a backup first. The backup should capture the original config before the edit.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The config directory is `config-change/service-config`.

The backup directory is `config-change/backups`.

The requested change is in `service-config/app.conf`.

The feature flag must change from `feature_x=disabled` to `feature_x=enabled` after the backup is created.

### Scope

- Config directory: `config-change/service-config`
- Backup archive: `config-change/backups/service-config-before-change.tar.gz`
- Config file to edit: `config-change/service-config/app.conf`
- Useful commands: `cat`, `tar`, `sed` or an editor, `grep`

### Your Goal

The config-change workspace should have a before-change backup and the requested current config.

When you are finished, `config-change/backups/service-config-before-change.tar.gz` must be a readable gzip-compressed archive containing the original `service-config` files with `feature_x=disabled`, while the current `config-change/service-config/app.conf` must contain `feature_x=enabled` and the other current config files must remain in place.

### Acceptance Criteria

- The backup archive exists and is a readable gzip-compressed tar archive.
- The archive contains the config files from `service-config`.
- The archived copy of `app.conf` still has the original `feature_x=disabled` line.
- The current `service-config/app.conf` has `feature_x=enabled`.
- The other current config files remain in place.

### Hints

<details>
<summary>How can I archive a directory with relative paths?</summary>

Run `tar` from the parent directory of the folder you want to archive, or use tar's directory option to change into that parent first.

</details>

<details>
<summary>How can I inspect a compressed tar archive?</summary>

Use `tar -tzf ARCHIVE` to list it, and `tar -xOzf ARCHIVE PATH` to print a file from inside it.

</details>

*This step is checked by the lab.*

## 3. Summary

You created a before-change backup archive of a config directory, then safely enabled a feature flag in the current config while preserving the original state inside the archive.

