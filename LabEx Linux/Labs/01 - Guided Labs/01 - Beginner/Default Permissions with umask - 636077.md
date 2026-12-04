# Default Permissions with umask

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Default Permissions, Permission Modes, File Creation |
| Lab page | [https://labex.io/labs/default-permissions-with-umask-636077](https://labex.io/labs/default-permissions-with-umask-636077) |

> In this lab, you will learn how to control default file permissions in Linux using the umask command. You will understand how umask values affect file creation and practice setting secure defaults.

## Steps

1. Introduction
2. Check Default umask *(checked)*
3. Verify Default Permissions *(checked)*
4. Set Strict Mode (umask 077) *(checked)*
5. Verify Secure File *(checked)*
6. Summary

---

## 1. Introduction

When a file is created, Linux uses `umask` (User Mask) to decide its permissions.

Think of it like a **Cookie Cutter**.

- **The Dough**: Maximum permissions (Read + Write).
- **The Mask**: What you *remove*.
- **The Cookie**: Final permissions.

In this lab, you will adjust this "Cutter" to secure new files by default.

This concept matters because permissions are not only changed after a file exists. Linux also has rules for how new files should begin life, and `umask` is a major part of that default behavior.

## 2. Check Default umask

Check your current "Cutter":

```bash
umask
```

Output:

```plaintext
002
```

**What does `002` mean?**

These are the points being **removed**.

That is the most important conceptual shift: `umask` does not describe what you want to grant. It describes what you want to subtract from the maximum default.

- **0**: Remove nothing (Keep full access).
- **2**: Remove Write.
- **7**: Remove Everything.

So `002` means:

- **User/Group**: Keep everything.
- **Others**: Remove Write.

*This step is checked by the lab.*

## 3. Verify Default Permissions

Linux starts with a base "Dough" of **666** for files (Read+Write).

Mask `002` calculation:

- Base: `666`
- Mask: `002`
- Result: **664**.

Create a file to test:

```bash
touch default_file.txt
ls -l default_file.txt
```

Output:

```plaintext
-rw-rw-r-- ... default_file.txt
```

Correct: `rw-` (6), `rw-` (6), `r--` (4).

This explains why new files often appear with a predictable pattern even before you run `chmod`. The shell and system are already applying defaults.

*This step is checked by the lab.*

## 4. Set Strict Mode (umask 077)

For secret projects, we want files to be born private.

We want to remove **everything** for Group and Others.

- 7 (Read+Write+Execute) to remove.

Set mask to **077**:

```bash
umask 077
```

Confirm:

```bash
umask
```

*This step is checked by the lab.*

## 5. Verify Secure File

Now create a new file:

```bash
touch secure_file.txt
```

Check permissions:

```bash
ls -l secure_file.txt
```

Output:

```plaintext
-rw------- 1 labex labex ... secure_file.txt
```

Perfect!

- Base: `666`
- Mask: `077`
- Result: **600** (`rw-------`).

Only you have access. Your mask stripped away all other rights automatically.

This is why `umask` is often used as a policy tool. Instead of fixing permissions after every new file is created, you can choose a safer default from the start.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how Linux decides default permissions. You learned:

- **Base Permissions**: Files start as `666` (Open to read/write).
- **umask**: The "Mask" or "Filter" that removes permissions.
- **002**: The default mask (Removes Write for others).
- **077**: The private mask (Removes Everything for others).

By setting your `umask`, you define the default security level for all your future work!

