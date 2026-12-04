# Users and Groups Explained

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | User Accounts, User Identity, Text Pattern Searching, File Viewing, Group Membership |
| Lab page | [https://labex.io/labs/users-and-groups-explained-636080](https://labex.io/labs/users-and-groups-explained-636080) |

> In this lab, you will learn how to audit system access entities by viewing and understanding user and group information on Linux systems using standard configuration files and commands.

## Steps

1. Introduction
2. View User List (/etc/passwd) *(checked)*
3. Identify Root User (UID 0) *(checked)*
4. Identify Your User *(checked)*
5. Check Groups (id) *(checked)*
6. Summary

---

## 1. Introduction

In this lab, you will learn how to find out "who" is on your Linux system.

Imagine an apartment complex:

- **Users**: Tenants.
- **Groups**: Access lists (Gym Group, Pool Group).

The system keeps a "Master Directory" of everyone. In this lab, we will open that directory.

Linux inherited a strong multi-user design from Unix. Even if you are the only visible person using a small lab system, the operating system still thinks in terms of accounts, groups, ownership, and controlled access.

## 2. View User List (/etc/passwd)

The "Master Directory" of users is `/etc/passwd`.

Think of this file like a spreadsheet. Columns are separated by colons `:`.

Historically, `/etc/passwd` really was one of the central account databases on Unix-like systems. Modern systems handle passwords more securely than older ones did, but the account record structure is still a foundational part of Linux identity management.

View the file:

```bash
cat /etc/passwd
```

Output example:

```plaintext
root:x:0:0:root:/root:/bin/bash
labex:x:5000:5000::/home/labex:/usr/bin/zsh
...
```

Let's break down `labex:x:5000:5000::/home/labex:/usr/bin/zsh`:

1. **Username**: `labex`
2. **Password**: `x` (stored elsewhere)
3. **User ID (UID)**: `5000`
4. **Group ID (GID)**: `5000`
5. **Info**: (Empty)
6. **Home**: `/home/labex`
7. **Shell**: `/usr/bin/zsh`

These fields connect directly to later topics in the course: identity, primary group membership, home directories, and which shell starts after login.

*This step is checked by the lab.*

## 3. Identify Root User (UID 0)

The **root** user is the Building Manager. They have keys to everything.

Find the root entry:

```bash
grep "^root" /etc/passwd
```

Output:

```plaintext
root:x:0:0:root:/root:/bin/bash
```

The UID (3rd field) is **0**. In Linux, **UID 0** means unlimited power.

That is why Linux permissions are usually discussed in terms of numeric identities as well as names. Names are convenient for humans, but internally the system pays very close attention to IDs.

*This step is checked by the lab.*

## 4. Identify Your User

Find your own entry (`labex`):

```bash
grep "^labex" /etc/passwd
```

Output:

```plaintext
labex:x:5000:5000::/home/labex:/usr/bin/zsh
```

Your **UID is 5000**.

Your **Home Directory** is `/home/labex`.

*This step is checked by the lab.*

## 5. Check Groups (id)

`/etc/passwd` only lists your primary group. To see all your "access passes", use `id`.

```bash
id
```

Output:

```plaintext
uid=5000(labex) gid=5000(labex) groups=5000(labex),27(sudo)...
```

This is your ID card:

- `uid`: Current user.
- `gid`: Primary group.
- `groups`: All group memberships.

You are in the `sudo` group (ID 27). This allows you to act as root!

Group membership is one of the main ways Linux manages shared access. Instead of granting permissions one user at a time for everything, the system can assign users to groups and then apply rules to those groups.

*This step is checked by the lab.*

## 6. Summary

In this lab, you explored the "Who's Who" of your Linux system. You learned:

- **Users** are defined in the `/etc/passwd` file.
- **UID 0** belongs to `root`, the system administrator (Building Manager).
- **UID 5000** is assigned to your user account in this system.
- **Groups** control access to shared resources.
- The `id` command shows your full identity, including which groups acting as "keys" you hold.

Understanding these identities is crucial because every permission in Linux—who can read a file or run a program—is based on these IDs.

