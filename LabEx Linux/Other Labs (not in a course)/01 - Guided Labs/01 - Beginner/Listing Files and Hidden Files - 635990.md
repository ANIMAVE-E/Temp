# Listing Files and Hidden Files

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Listing, Filesystem Paths, File Metadata, Permission Modes, Filesystem Hierarchy |
| Lab page | [https://labex.io/labs/listing-files-and-hidden-files-635990](https://labex.io/labs/listing-files-and-hidden-files-635990) |

> In this lab, you will learn how to list files in Linux using the ls command. You will explore various options to view file details, permissions, hidden files, and recursive directory structures.

## Steps

1. Introduction
2. Basic Listing *(checked)*
3. View Details *(checked)*
4. Show Hidden Files *(checked)*
5. Recursive Listing *(checked)*
6. Summary

---

## 1. Introduction

In the previous lab, you learned that the Linux file system is a giant tree. Now, you need a way to look at the leaves (files) on those branches.

The command for this is `ls` (short for **list**). It is likely the command you will use most often.

That is because "look before you act" is one of the healthiest habits in Linux. Before copying, moving, deleting, or editing anything, experienced users usually inspect the directory first. `ls` is often the first command in that habit.

In this lab, you will learn how to:

- Get detailed "ID cards" for files (size, owner, date).
- See "invisible" files that are normally hidden.
- Look deep into sub-folders without entering them.

All operations will be performed in your project workspace: `/home/labex/project`.

## 2. Basic Listing

When you enter a room (directory), the first thing you usually do is look around. That is exactly what `ls` does.

First, confirm your location using `pwd`:

```bash
pwd
```

It should say `/home/labex/project`.

Now, simply say "List":

```bash
ls
```

You will see a list of names:

```plaintext
data  document.md  file1.txt  file2.txt  logs  script.py
```

This default view is clean and simple. It tells you "Yes, these files exist." However, it doesn't tell you much else—is `data` a large file or a folder? Is `script.py` new or old?

This is why beginners should not treat `ls` as a single command with one fixed behavior. It is better to think of it as a viewing tool that can present the same directory in several different levels of detail depending on the options you add.

To answer those questions, we need more power.

*This step is checked by the lab.*

## 3. View Details

To see details, we use a "flag" or "option". Arguments that start with a dash `-` modify how a command behaves.

This command-line style appears throughout Linux. A command name usually gives you the main action, while options let you refine how that action is performed. Learning to read option letters is part of becoming comfortable with shell tools.

The `-l` option stands for **long format**. Think of it as asking to see the **ID Card** for every file.

Run this command:

```bash
ls -l
```

Now you get a lot of information!

```plaintext
total 4
drwxrwxr-x 2 labex labex 4096 Oct 25 10:00 data
-rw-rw-r-- 1 labex labex    0 Oct 25 10:00 document.md
...
```

Let's decode this ID Card line by line (using `data` as an example):

1. **The Code** (`drwxrwxr-x`): This tells us permissions.
   - The first letter is key: `d` means **Directory** (folder). `-` means a regular file.
   - So, `data` is a directory, and `document.md` is a file.
2. **The Owner** (`labex labex`): Who owns the file.
3. **The Size** (`4096`): Size in bytes.
4. **The Timestamp** (`Oct 25 10:00`): Last modified time.
5. **The Name** (`data`): The file's name.

This view is essential when checking if something is a folder or file.

You will study permissions more deeply in a later module, so do not worry if the first column still feels mysterious. For now, the important lesson is that `ls -l` gives structural and ownership information, not just names.

*This step is checked by the lab.*

## 4. Show Hidden Files

Linux has a clever way of hiding clutter. Any file starting with a **dot** (`.`) is hidden from the standard `ls` command. These are usually configuration files.

These files are often called **dotfiles**. Many Linux tools and shells use them to store settings in a user's home directory. They are not secret or protected; they are simply hidden from the default listing so normal views stay less cluttered.

To see these invisible files, use the `-a` option (stands for **all**).

```bash
ls -a
```

Suddenly, new files appear!

```plaintext
.  ..  .config  .gitignore  .hidden_secret  data  document.md ...
```

You found them!

- `.config`, `.gitignore`: These are hidden configuration files.
- `.`: Represents the "Current Directory".
- `..`: Represents the "Parent Directory".

### Combining Flags

**Pro Tip:** You can combine options! To see **Long** details of **All** files, mash the flags together:

```bash
ls -la
```

(The order doesn't matter; `ls -al` works too!)

This is another small but useful command-line pattern: short options can often be grouped together. Once you recognize that style, many Linux commands become easier to read.

*This step is checked by the lab.*

## 5. Recursive Listing

Finally, imagine you have a folder containing many sub-folders. `ls` only shows the top layer.

To see everything inside every sub-folder, use the `-R` option (stands for **Recursive**). **Note: This must be a capital R.**

```bash
ls -R
```

The output "walks" down the tree:

1. Lists files in the current room.
2. Sees the `logs` folder and looks inside.
3. Inside `logs`, sees `archive` and looks inside that too!

```plaintext
./logs:
archive  current.log

./logs/archive:
old.log
```

This is like using an X-Ray scanner to see the contents of all boxes without opening them one by one.

**Caution:** `ls -r` (lowercase r) does something completely different (reverses sort order). Linux commands are **case-sensitive**!

*This step is checked by the lab.*

## 6. Summary

You are now a master of listing files!

- `ls`: "What is in here?" (Basic list)
- `ls -l`: "Show me the ID cards." (Long details: permissions, owners, size)
- `ls -a`: "Show me the hidden stuff." (All files, including dotfiles)
- `ls -R`: "Show me deep inside." (Recursive list)
- `ls -la`: Combine powers!

In the next lab, you will stop just looking at files and start creating them.

