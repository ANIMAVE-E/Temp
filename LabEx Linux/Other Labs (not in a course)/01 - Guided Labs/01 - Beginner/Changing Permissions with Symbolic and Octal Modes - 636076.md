# Changing Permissions with Symbolic and Octal Modes

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modes, Permission Modification, File Creation, Output Redirection |
| Lab page | [https://labex.io/labs/changing-permissions-symbolic-and-octal-636076](https://labex.io/labs/changing-permissions-symbolic-and-octal-636076) |

> In this lab, you will learn how to control file access security in Linux. You will master both symbolic and octal methods for changing file permissions using the chmod command.

## Steps

1. Introduction
2. Create Script *(checked)*
3. Make Executable (Symbolic Mode) *(checked)*
4. Remove Permissions (Symbolic Mode) *(checked)*
5. Set Permissions (Octal Mode) *(checked)*
6. Summary

---

## 1. Introduction

The command to change permissions is `chmod` (Change Mode).

Two ways to use it:

1. **Symbolic Mode** (Relative): "Add execute". Good for tweaks.
2. **Octal Mode** (Absolute): "Set to 644". Good for resetting.

In this lab, you will use both to secure a script.

This distinction is practical. Symbolic mode is often better when you want to adjust one specific capability, while octal mode is better when you want to define the full final state precisely.

## 2. Create Script

Create a simple script `runme.sh`:

```bash
cd ~/project
echo 'echo "Hello, LabEx!"' > runme.sh
```

Check default permissions:

```bash
ls -l runme.sh
```

Output:

```plaintext
-rw-rw-r-- 1 labex labex ... runme.sh
```

Notice the permissions: `-rw-rw-r--`. There are **no `x` (Execute)** permissions. You cannot run this program yet.

This surprises many beginners when they first create scripts. A file containing shell commands is still just a text file until Linux is told it may be executed.

*This step is checked by the lab.*

## 3. Make Executable (Symbolic Mode)

If you run `./runme.sh` now, it fails (`Permission denied`).

We need to add Executable (`x`) permission.

**Symbolic Syntax**: `[Who][Action][What]`

- Who: `u` (User), `g` (Group), `o` (Others), `a` (All).
- Action: `+` (Add), `-` (Remove).
- What: `r`, `w`, `x`.

Add execute for **everyone**:

```bash
chmod +x runme.sh
```

(If "Who" is omitted, `chmod` assumes `a` for all).

That shorthand is convenient, but it is also a reason to read permission changes carefully. A short command can affect more users than you intended if you do not pay attention to who is being targeted.

Verify:

```bash
ls -l runme.sh
./runme.sh
```

It works!

*This step is checked by the lab.*

## 4. Remove Permissions (Symbolic Mode)

Now, let's secure it. Strangers ("Others") can currently Read (`r`) the file.

Let's **Remove (-)** Read (`r`) from **Others (o)**.

```bash
chmod o-r runme.sh
```

Check:

```bash
ls -l runme.sh
```

The last three chars should be `--x` (or `---`). The `r` is gone.

Symbolic mode is good for this kind of targeted adjustment because it lets you think in terms of "remove this one capability from this one class of users."

*This step is checked by the lab.*

## 5. Set Permissions (Octal Mode)

Sometimes you want to set the exact state, ignoring previous settings. Use **Octal Mode**.

That is why administrators often prefer octal mode in scripts and documentation. It is compact and unambiguous about the final result.

Let's make the file **Private** (Read+Write for User only).

Target:

1. **User**: Read + Write (4 + 2 = **6**)
2. **Group**: None (**0**)
3. **Others**: None (**0**)

Code: **600**.

```bash
chmod 600 runme.sh
```

Verify:

```bash
ls -l runme.sh
```

Output:

```plaintext
-rw------- 1 labex labex ...
```

Perfect. Total privacy.

*Note: You removed Execute (x) for yourself. You can no longer run `./runme.sh`. To fix this, you'd use `700` (User: rwx).*

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to control access. You learned:

- **Symbolic Mode** (`chmod +x`): Best for adding/removing specific rights without changing others.
- **Octal Mode** (`chmod 600`): Best for setting a definitive security policy from scratch.
- **Security**: The importance of removing permissions for "Others" to protect secrets.

**Quick Reference:**

- `chmod +x file`: Make executable.
- `chmod 777 file`: Give everyone every permission (Don't do this!).
- `chmod 600 file`: Make private (Read/Write for you only).
- `chmod 755 file`: Standard for public scripts (You change/run; others run).

