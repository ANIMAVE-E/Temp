# Secure Team Workspace

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 35 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Group Membership, User Identity, Directory Creation, Filesystem Paths, File Ownership, Permission Modification, Permission Modes |
| Lab page | [https://labex.io/labs/linux-secure-team-workspace-636321](https://labex.io/labs/linux-secure-team-workspace-636321) |

> In this challenge, you will set up a secure shared workspace for a development team, managing users, groups, and advanced directory permissions.

## Steps

1. Introduction
2. Verify Developer Aliases *(checked)*
3. Create Workspace Directory *(checked)*
4. Assign Group Ownership *(checked)*
5. Secure Directory Permissions *(checked)*
6. Summary

---

## 1. Introduction

You are a **Junior Engineer**. Two new developers, **Alice** and **Bob**, have joined.

**Your Mission**:

1. **Verify** Alice's account and group.
2. **Create** a shared workspace `/srv/dev`.
3. **Secure** it so only developers can access it.

This is a classic "Day 1" Linux admin task.

## 2. Verify Developer Aliases

Verify that **Alice** exists and is in the `developers` group.

### Tasks

1. **Inspect Alice**: Run a command that displays user and group information for `alice`.
2. **Confirm Membership**: Check that `developers` appears in the reported group list.

### Requirements

- Run `id` for the user `alice`.
- The output must show that `alice` exists and belongs to the `developers` group.

### Examples

```bash
id root
```

### Hints

<details>
<summary>Hint: Check user identity details</summary>

Use the command that prints a user's UID, primary group, and supplementary groups, then run it for `alice`.

</details>

*This step is checked by the lab.*

## 3. Create Workspace Directory

Create the shared location `/srv/dev`.

### Tasks

1. **Create Workspace**: Create the directory `/srv/dev`.
2. **Use Elevated Privileges**: Create it with `sudo`.

### Requirements

- The directory must be created at the exact path `/srv/dev`.
- Use `sudo` when creating it.

### Examples

```bash
sudo mkdir /var/logs/myapp
```

### Hints

<details>
<summary>Hint: Create the exact directory path</summary>

Use `mkdir` with elevated privileges and create the directory at `/srv/dev`, not under your home directory.

</details>

*This step is checked by the lab.*

## 4. Assign Group Ownership

Make the `developers` group the owner of the folder.

### Tasks

1. **Assign Group**: Change the group owner of `/srv/dev` to `developers`.

### Requirements

- Use `chgrp`.
- Run the command against `/srv/dev`.
- Set the group owner to `developers`.
- Use `sudo`.

### Examples

```bash
sudo chgrp admin /path/to/folder
```

### Hints

<details>
<summary>Hint: Change only the group owner</summary>

Use the command that changes a file or directory's group without changing its user owner.

</details>

*This step is checked by the lab.*

## 5. Secure Directory Permissions

Lock it down.

### Tasks

- Set permissions on `/srv/dev` so the owner has `rwx`, the group has `rwx`, and others have no permissions.

### Requirements

- Use `chmod` with Octal notation.
- Apply the permission mode `770` to `/srv/dev`.
- After the change, owner and group must have full access, and others must have none.

### Examples

```bash
sudo chmod 444 file
```

### Hints

<details>
<summary>Hint: Use octal permissions</summary>

Use `chmod` with the octal value that gives full access to owner and group and no access to others.

</details>

*This step is checked by the lab.*

## 6. Summary

Great work! You have configured a secure shared workspace.

In this challenge, you:

1. **Audited Users**: Verified account setup.
2. **Created Structure**: Built `/srv/dev`.
3. **Managed Ownership**: Assigned group ownership.
4. **Secured Permissions**: Used `chmod 770` to block strangers.

This pattern is fundamental for Linux file security.

