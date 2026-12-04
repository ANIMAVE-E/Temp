# Absolute and Relative Paths

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, Filesystem Paths, Directory Listing, Filesystem Hierarchy |
| Lab page | [https://labex.io/labs/absolute-and-relative-paths-635938](https://labex.io/labs/absolute-and-relative-paths-635938) |

> In this lab, you will learn how to navigate the Linux filesystem using absolute and relative paths. Master essential navigation shortcuts including home directory, parent directory, and previous directory navigation.

## Steps

1. Introduction
2. Go Home *(checked)*
3. Go to Root *(checked)*
4. Use Relative Paths *(checked)*
5. Move Up a Level *(checked)*
6. Go Back *(checked)*
7. Summary

---

## 1. Introduction

Welcome to the jungle! The Linux file system is tree-shaped, but upside down.

- The **Root** (`/`) is at the top.
- **Directories** (branches) spread downwards.
- **Files** (leaves) hang at the ends.

So far, you know how to "teleport" to a specific room using its full address (Absolute Path). But what if you just want to "go next door" or "go back"?

This is where navigation starts to feel efficient instead of mechanical. Beginners often overuse full paths because they are explicit. That is a good starting habit. But Linux becomes much more comfortable once you understand how to move relative to where you already are.

These shortcuts are part of what makes command-line work fast. Skilled Linux users are not necessarily typing more than everyone else. Often, they are simply using the filesystem model more fluently.

In this lab, you will learn the shortcuts that make Linux navigation fast and fluid:

1. **The Home Button**: `~`
2. **The Root**: `/`
3. **Relative Navigation**: "Go down here" vs "Go directly to X".
4. **Climbing Up**: `..`
5. **The Back Button**: `-`

## 2. Go Home

Every user in Linux has a personal space called the **Home Directory**. This is where your files live.

For a standard user, the home directory is the default "base camp." Many commands and shortcuts are designed around the assumption that each user has one personal starting location.

On many Linux systems, user home directories live under `/home`. That is why your own home appears as `/home/labex`. This layout helps keep personal files separate from system-wide files.

No matter where you are in the system, you can always teleport home instantly using the tilde symbol: **`~`**.

Check where you are by running `pwd`. Likely output is `/home/labex/project`.

Now, go home by typing `cd` followed by the tilde.

```bash
cd ~
```

*Note: Typing just `cd` (with no arguments) also takes you home!*

This shortcut is useful because many workflows naturally return to home before moving somewhere else. It gives you a predictable place to reset.

Verify your new location:

```bash
pwd
```

Output: `/home/labex`

You are now in your personal base of operations.

*This step is checked by the lab.*

## 3. Go to Root

Now let's go to the very top of the tree: The **Root**.

It is represented by a single forward slash: **`/`**.

The root directory is not the same thing as the root user. They share the same word, but they refer to different concepts. The **root directory** is the top of the filesystem. The **root user** is the administrator account. Beginners often mix these up, so it is worth separating them early.

Go to Root by typing:

```bash
cd /
```

Let's look around using the `ls` command (List):

```bash
ls
```

Output:

```plaintext
bin   dev  home  lib32  libx32  mnt  proc  run   srv  tmp  var
boot  etc  lib   lib64  media   opt  root  sbin  sys  usr
```

These are the system folders. Notice the `home` directory in the list? We will use that next.

At this stage, you do not need to memorize every top-level directory. What matters is recognizing that Linux organizes everything into one tree that begins at `/`.

Still, a few names are worth gradually becoming familiar with. For example, `/home` usually contains user files, `/tmp` holds temporary files, and `/etc` commonly stores system configuration. You will meet these directories again throughout the course.

This was an example of an **Absolute Path**. We told the system *exactly* where to go (`/`).

*This step is checked by the lab.*

## 4. Use Relative Paths

You are currently standing at the Root (`/`). If you look at the `ls` output, you can see a folder named `home` right in front of you.

Do you need to type the full address `cd /home`? No! You can simply walk in.

This is called a **Relative Path**.

A relative path is interpreted from your current location. That is why `pwd` remains important: if you do not know where you are standing, it is harder to predict where a relative path will lead.

This is the same idea people use in natural language. "Go to the room next door" only makes sense if everyone agrees on the starting point. Relative paths work the same way.

Walk into home by simply typing the name of the directory:

```bash
cd home
```

Check your location:

```bash
pwd
```

Output: `/home`

### Visualizing the Difference

- **Absolute**: `cd /home` (Like saying "Teleport to 123 Main St")
- **Relative**: `cd home` (Like saying "Walk into the next room")

Relative paths only work if the folder is in your current directory.

This is one reason many documentation examples show both absolute and relative forms. Absolute paths are unambiguous. Relative paths are shorter and faster once your position is clear.

*This step is checked by the lab.*

## 5. Move Up a Level

What if you want to go back up? In a graphical file explorer, you usually click an "Up" arrow.

In Linux, the "Up" arrow is **`..`** (two dots).

`..` always means **"The Parent Directory"** (the folder that contains your current one).

This is a structural shortcut built into the filesystem. You will use it constantly, especially when moving around without typing long paths.

Together, `.` and `..` are two of the oldest and most common navigation ideas in Unix-like systems. They are small symbols, but they represent a deep idea: every directory sits inside a hierarchy.

You are currently in `/home`. Let's go back up to `/`.

```bash
cd ..
```

Verify you are back at the root:

```bash
pwd
```

Output: `/`

You can chain these! `cd ../..` moves you up two levels at once.

*This step is checked by the lab.*

## 6. Go Back

Imagine you are working deep in a folder structure, then quickly jump to `/tmp` to check something. Do you have to type the long path to return?

No! Linux has a **"Back Button"**: The dash **`-`**.

You just moved from `/home` to `/`. Let's toggle back to `/home` instantly.

```bash
cd -
```

The system prints the directory it returned to:

```plaintext
/home
```

Type it again to return to `/`:

```bash
cd -
```

Output: `/`

This is a lifesaver when switching between two locations.

It is especially helpful in real administration tasks where you repeatedly compare two directories, such as a config directory and a log directory.

*This step is checked by the lab.*

## 7. Summary

You are now a certified Linux Navigator!

Recap of your new toolbox:

- **`cd ~`**: Teleport Home.
- **`cd /`**: Go to the Root.
- **`cd folder`**: Step into a folder (Relative).
- **`cd ..`**: Step up to the parent (Up).
- **`cd -`**: Go back to the previous location (Back).

With these shortcuts, you can move around the file system faster than any mouse user ever could!

