# Reading Permission Bits

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Permission Modes, Output Redirection, File Metadata |
| Lab page | [https://labex.io/labs/reading-permission-bits-636079](https://labex.io/labs/reading-permission-bits-636079) |

> In this lab, you will learn how to read and understand Linux file permission notation, specifically decoding the 'rwx' characters and calculating their octal values.

## Steps

1. Introduction
2. Inspect Permissions (ls -l) *(checked)*
3. Decode User Permissions *(checked)*
4. Decode Group/Other Permissions *(checked)*
5. Calculate Octal Value *(checked)*
6. Summary

---

## 1. Introduction

Every file has "permission bits" (security badges).

Three basic actions:

- **Read (r)**: See contents.
- **Write (w)**: Modify/Delete.
- **Execute (x)**: Run as program.

Three categories of people:

1. **User (u)**: Owner.
2. **Group (g)**: Team.
3. **Others (o)**: Everyone else.

In this lab, you will decode strings like `-rw-r--r--` and numbers like `644`.

This permission system can feel mechanical at first, but it is one of the core reasons Linux can safely support many users on the same system.

## 2. Inspect Permissions (ls -l)

Use `ls -l` to see the permission code.

```bash
cd ~/project
ls -l
```

Output:

```plaintext
-rw-r--r-- 1 labex labex 0 Oct 25 10:00 practice_file
```

The first column `-rw-r--r--` is the key:

1. **Type**: First char (`-` = file, `d` = directory).
2. **User**: Next 3 chars (`rw-`).
3. **Group**: Next 3 chars (`r--`).
4. **Others**: Last 3 chars (`r--`).

That first column is compact, but it carries a lot of meaning. Linux tools often compress important security information into short symbolic forms, so learning to read them is a major skill.

*This step is checked by the lab.*

## 3. Decode User Permissions

Let's decode the **User** block (`rw-`).

- **r**: Read (Yes).
- **w**: Write (Yes).
- **-**: Execute (No).

The user can read and edit, but not run it.

For ordinary text files, the lack of execute permission is normal. Execute becomes important when a file is meant to be run as a program or script.

Record this:

```bash
echo "rw-" > user_perm.txt
```

*This step is checked by the lab.*

## 4. Decode Group/Other Permissions

**Group Permissions** (`r--`):

- **r**: Read (Yes).
- **-**: Write (No).
- **-**: Execute (No).

Group members can only read.

**Other Permissions** (`r--`):

- Same as group. Strangers can only read.

Record them:

```bash
echo "r--" > group_perm.txt
echo "r--" > others_perm.txt
```

*This step is checked by the lab.*

## 5. Calculate Octal Value

Why 644? It's **Octal Notation** (a Point System).

Octal notation looks strange only until you notice the pattern. Each three-character permission block becomes one digit, which makes it faster to express complete permission sets.

**The Rules:**

- **Read (r)** = 4
- **Write (w)** = 2
- **Execute (x)** = 1
- **-** = 0

**Calculate 644 (`rw-r--r--`)**:

1. **User (`rw-`)**: 4 + 2 + 0 = **6**
2. **Group (`r--`)**: 4 + 0 + 0 = **4**
3. **Others (`r--`)**: 4 + 0 + 0 = **4**

Result: **644**.

Common codes:

- **777**: Everyone does everything (Insecure!).
- **755**: User does everything; others read/execute.
- **600**: Private file (User read/write only). "Secret Diary" mode.

These common values show up often enough that Linux users gradually begin to recognize them on sight, much like common road signs.

Record the value:

```bash
echo "644" > octal_value.txt
```

*This step is checked by the lab.*

## 6. Summary

In this lab, you decoded the matrix of Linux permissions. You learned:

- **The Structure**: `User` | `Group` | `Others`.
- **The Symbols**: `r` (Read), `w` (Write), `x` (Execute).
- **The Octal Math**:
  - Read = 4
  - Write = 2
  - Execute = 1

When you see a permission like `644`, you now know it means "Owner can edit (4+2), but everyone else can only look (4)."

In the next lab, you will learn how to **change** these permissions using the `chmod` command to secure your files!

