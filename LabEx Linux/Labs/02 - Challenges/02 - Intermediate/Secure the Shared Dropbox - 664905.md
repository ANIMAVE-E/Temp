# Secure the Shared Dropbox

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, Permission Modification, Special Permissions |
| Lab page | [https://labex.io/labs/linux-secure-the-shared-dropbox-664905](https://labex.io/labs/linux-secure-the-shared-dropbox-664905) |

> Fix shared dropbox permissions while keeping a private credential file protected.

## Steps

1. Introduction
2. Secure the Shared Dropbox *(checked)*
3. Summary

---

## 1. Introduction

Shared dropboxes need a careful permissions balance. Team members must be able to add handoff files in the shared area, while private credentials or notes in the same tree must not become readable by the group or everyone else.

In this challenge, a shared dropbox was unpacked with mixed-up permissions. The expected result is a team intake directory that supports group handoffs and a private credential file that is no longer broadly readable.

## 2. Secure the Shared Dropbox

The shared dropbox tree has two different access needs. The team intake directory should be usable by the project owner and the `dropbox-team` group, while the private credential file must be readable only by its owner.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The team intake directory is `shared-dropbox/team/incoming`, and the expected team group is `dropbox-team`.

The private credential file is `shared-dropbox/private/client-token.txt`. At the start, the tree does not satisfy both the shared team access requirement and the private credential requirement.

### Scope

- Team intake directory: `shared-dropbox/team/incoming`
- Expected group: `dropbox-team`
- Private file: `shared-dropbox/private/client-token.txt`
- Useful commands: `ls -ld`, `stat`, `chmod`, `chgrp`, `sudo`

### Your Goal

The shared dropbox should support team intake work while keeping the credential file private.

When you are finished, `shared-dropbox/team/incoming` must be owned by `labex:dropbox-team`, allow owner and group to read, write, and enter it, and have setgid enabled so new files inherit `dropbox-team`. `shared-dropbox/private/client-token.txt` must be readable and writable only by its owner.

### Acceptance Criteria

- The team intake directory has owner `labex` and group `dropbox-team`.
- The team intake directory is readable, writable, and enterable by both owner and group.
- The team intake directory has the setgid bit enabled.
- The private credential file is readable and writable only by its owner.

### Hints

<details>
<summary>How can I see the exact permission bits?</summary>

Use `stat -c '%U %G %A %a' PATH` for owner, group, symbolic permissions, and octal mode.

</details>

<details>
<summary>What does group inheritance on a directory use?</summary>

On a directory, the setgid bit makes newly created files and subdirectories inherit the directory group.

</details>

*This step is checked by the lab.*

## 3. Summary

You repaired a shared intake directory for group collaboration, enabled group inheritance with setgid, and protected a private credential file from group and world access.

