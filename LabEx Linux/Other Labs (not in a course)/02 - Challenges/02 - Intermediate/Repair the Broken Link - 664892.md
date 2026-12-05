# Repair the Broken Link

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Filesystem Links, File Removal |
| Lab page | [https://labex.io/labs/linux-repair-the-broken-link-664892](https://labex.io/labs/linux-repair-the-broken-link-664892) |

> Repoint a broken symbolic link so a client path reaches the current release file.

## Steps

1. Introduction
2. Repair the Broken Link *(checked)*
3. Summary

---

## 1. Introduction

Symbolic links are useful only while their targets exist. When a target is retired, the link can remain in place but stop resolving to a usable file.

In this challenge, a client reads a release note through a stable path, but that path is now a broken symbolic link. Your job is to leave the stable client path pointing to the current release note.

## 2. Repair the Broken Link

The client path is supposed to stay stable across releases, but its symbolic link still points to a retired target. The current release file exists; the link is what needs repair.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The stable client path is `broken-link/client/current-note.txt`.

The current release file is `broken-link/releases/2026-06/release-note.txt`.

The stable client path is already a symbolic link, but it does not resolve to a real file.

### Scope

- Client link: `broken-link/client/current-note.txt`
- Current release file: `broken-link/releases/2026-06/release-note.txt`
- Check script: `broken-link/check-client-note.sh`
- Useful commands: `ls`, `cat`, `readlink`, `rm`, `ln`

### Your Goal

The stable client path should work again as a symbolic link.

When you are finished, `broken-link/client/current-note.txt` must be a symbolic link that resolves to `broken-link/releases/2026-06/release-note.txt`, the current release file must stay in its release directory, and `broken-link/check-client-note.sh` must pass.

### Acceptance Criteria

- `broken-link/client/current-note.txt` is a symbolic link.
- The link resolves to `broken-link/releases/2026-06/release-note.txt`.
- Reading the client path shows the current release note.
- The client check script prints a successful result.

### Hints

<details>
<summary>How can I see the old broken target?</summary>

Use `ls -l` or `readlink` on the client path. A broken symbolic link can still show its stored target even when the target does not exist.

</details>

<details>
<summary>Can I recreate the symbolic link?</summary>

Yes. It is fine to remove the broken link and create a new symbolic link at the same path.

</details>

*This step is checked by the lab.*

## 3. Summary

You repaired a broken symbolic link so a stable client path reaches the current release note without moving or renaming the release file.

