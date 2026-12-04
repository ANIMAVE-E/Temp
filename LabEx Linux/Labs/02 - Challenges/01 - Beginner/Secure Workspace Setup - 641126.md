# Secure Workspace Setup

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Access Control Models, Group Membership, Elevated Privileges, File Ownership, Permission Modes, Permission Modification |
| Lab page | [https://labex.io/labs/challenge-secure-workspace-setup-641126](https://labex.io/labs/challenge-secure-workspace-setup-641126) |

> In this challenge, you must secure a sensitive configuration directory. You will create a dedicated user group, assign correct ownership, and enforce strict permissions to prevent unauthorized access.

## Steps

1. Introduction
2. Establish Group Identity *(checked)*
3. Secure the Directory *(checked)*
4. Summary

---

## 1. Introduction

A security audit on `server-gamma` has revealed a critical vulnerability. The directory `/srv/config`, which contains sensitive application secrets, is currently configured with `777` permissions—meaning anyone can read, write, or delete files inside it.

Your task is to lock down this directory immediately.

**Goals:**

1. **Create** a dedicated group for the operations team.
2. **Assign** the directory ownership to this group.
3. **Restrict** permissions so only the owner and group have access.

## 2. Establish Group Identity

To begin hardening the environment, you must create a formal structure for access management. You will start by creating a dedicated system group that will be used to grant permissions to authorized operations personnel.

### Tasks

Create a group named `devops` for the operations team.

### Requirements

- The group `devops` must exist in `/etc/group`.

### Examples

After this step, searching `/etc/group` should show an entry that begins with `devops:`.

### Hints

<details>
<summary>Hint: Creating groups</summary>

Use the standard Linux command for creating groups. You may need elevated privileges.

</details>

*This step is checked by the lab.*

## 3. Secure the Directory

With the `devops` group established, you can now apply strict security controls to the configuration directory. This involves reassigning group ownership and implementing a precise permission mask to eliminate public access.

### Tasks

Change the group owner of `/srv/config` to `devops`, then change the directory permissions to `770`.

### Requirements

- `/srv/config` group owner must be `devops`.
- `/srv/config` permissions must be `rwxrwx---`.

### Examples

After this step, `ls -ld /srv/config` should show the group as `devops` and the mode as `drwxrwx---`.

### Hints

<details>
<summary>Hint: chown and chmod</summary>

You need one command to change the group ownership and another command to remove access from `others`.

</details>

*This step is checked by the lab.*

## 4. Summary

You have successfully secured the server environment.

1. **Identity Management**: Created a functional `devops` group.
2. **Access Control**: Removed dangerous public access (`o=rwx`) from the configuration directory.

The `/srv/config` directory is now safe from unauthorized prying eyes.

