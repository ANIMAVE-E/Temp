# Linux Directory Structure Overview

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Filesystem Hierarchy, Directory Listing, Filesystem Paths, Command Lookup, File Viewing |
| Lab page | [https://labex.io/labs/linux-directory-structure-overview-635989](https://labex.io/labs/linux-directory-structure-overview-635989) |

> In this lab, you will explore the Linux Filesystem Hierarchy Standard (FHS). You will learn to navigate the root directory, understand the purpose of key directories like /bin, /etc, and /home, and gain a foundational understanding of how Linux organizes files and system resources.

## Steps

1. Introduction
2. Explore the Root *(checked)*
3. Explore the Toolbox /bin *(checked)*
4. Explore Configurations /etc *(checked)*
5. Explore Home /home *(checked)*
6. Summary

---

## 1. Introduction

Welcome! In this lab, you will explore the fundamental structure of the Linux operating system.

If you are coming from Windows, you are used to seeing drive letters like **C:** and **D:**. Linux is different. In Linux, there is no "My Computer" with separate drives. Instead, everything is organized into a single, massive tree structure.

This unified layout is one of the big ideas inherited from Unix. Rather than teaching users to think in terms of many separate "places," Linux presents one main filesystem tree and then attaches storage devices, system resources, and user data into that tree. That design is a major reason Linux paths feel so central.

**The Tree Analogy**

Imagine the entire system as an upside-down tree.

- **The Root (`/`)**: This is the top of the tree. Everything starts here.
- **Branches (Directories)**: From the root, major branches grow out (like `bin`, `etc`, `home`).
- **Leaves (Files)**: At the end of the branches are the files.

In this lab, you will climb this tree. You will start at the root, look into the "toolbox" where commands are kept, check the "settings" folder, and finally visit your own "personal room".

You do not need to memorize the full filesystem hierarchy today. The goal is to build a mental map of the most important top-level directories so later commands feel like movement inside a real structure instead of random text.

## 2. Explore the Root

Let's start our journey at the very beginning: the **Root**.

In Linux, the root directory is represented by a single forward slash `/`. It is the parent of all other directories and files. There is nothing "above" the root.

It is worth separating two similar-looking words early: the **root directory** is the top of the filesystem tree, while the **root user** is the administrator account. Beginners often mix them up because both use the word "root," but they refer to different concepts.

To see what is inside the root directory, we use the `ls` (list) command.

Run the following command in your terminal:

```bash
ls -F /
```

- `ls`: List files.
- `/`: The place we want to look (the root).
- `-F`: A helpful option that adds a symbol to names (like `/` for folders or `@` for links) to help you identify them.

You should see output similar to this:

```plaintext
bin@   dev/  home/  lib32@  libx32@  mnt/  proc/  run/   srv/  tmp/  var/
boot/  etc/  lib@   lib64@  media/   opt/  root/  sbin@  sys/  usr/
```

This is the top-level view of your Linux system. While it might look crowded, each directory has a specific purpose:

- `boot/`: Startup files.
- `dev/`: Hardware devices (like disks are displayed as files here).
- `tmp/`: Temporary scratchpad.
- `usr/`: User programs and data.

The presence of these standard directory names is not accidental. Linux distributions broadly follow a convention called the **Filesystem Hierarchy Standard (FHS)**, which describes the expected purpose of major directories. You do not need the full specification now, but it is helpful to know that this structure is meant to be predictable across systems.

For now, just remember: **Everything starts at `/`.**

*This step is checked by the lab.*

## 3. Explore the Toolbox /bin

Now let's look at one of the most important branches: `/bin`.

`/bin` stands for **Binaries**. In the computer world, "binary" is a term for an executable program or application.

In older Unix and Linux systems, `/bin` contained the essential command-line tools needed for basic system operation. On many modern distributions, `/bin` may actually point into another directory such as `/usr/bin`, but the historical idea remains the same: this is where important command programs live.

**The Toolbox Analogy**

Think of `/bin` as the system's **Toolbox**. When you need a hammer, a screwdriver, or a wrench, you go to the toolbox. Similarly, when you need to use a command like `ls` (list) or `cp` (copy), the system looks in `/bin` to find the tool.

Let's peek inside this toolbox:

```bash
ls /bin
```

That's a lot of tools! Every word listed there is a command you can potentially use.

Let's check where the `bash` program (your current shell) lives:

```bash
which bash
```

It should reply with `/usr/bin/bash` or `/bin/bash`.

This teaches us a key concept: **Commands are just files**. They aren't magic; they are programs stored in a directory, waiting for you to run them.

That idea is very important for beginners. When you type a command, the shell is not inventing behavior out of nowhere. It is locating a program file and asking the operating system to execute it.

*This step is checked by the lab.*

## 4. Explore Configurations /etc

Next stop: `/etc`.

The `/etc` directory is where configuration lives. A great way to remember it is **Editable Text Configuration**.

That explanation is a useful memory trick, even though the historical origin of the name `/etc` is older and less clear-cut. In practice, many Linux administrators still remember `/etc` as "the place where system configuration lives," which is the important part for your daily work.

**The Control Panel**

Think of `/etc` as the **Settings** app on your phone.

- Want to change the system name? It's in `/etc`.
- Want to add new users? It's in `/etc`.
- Want to configure the network? It's in `/etc`.

The beautiful thing about Linux is that these settings aren't hidden behind complex menus; they are plain text files you can read.

This is one reason Linux administration works so well over text connections. If configuration is stored in readable files, it can be inspected, searched, copied, version-controlled, and automated more easily than settings buried in a graphical interface.

Let's list the contents:

```bash
ls /etc
```

You will see many files ending in `.conf` (configuration) or folder names of software.

Let's read the file that names your OS version, `/etc/os-release`. We'll use the `cat` command to print its content:

```bash
cat /etc/os-release
```

You should see details like `NAME="Ubuntu"` and `VERSION="22.04"`. You just read a system setting directly!

*This step is checked by the lab.*

## 5. Explore Home /home

Finally, let's visit the directory that matters most to you: `/home`.

**The Overview**

- `/` (Root): Belongs to the system.
- `/bin` (Binaries): Tools for everyone.
- `/etc` (Config): Settings for everyone.
- `/home`: **Private user space.**

In Linux, every user gets their own private directory inside `/home`. Since your username is `labex`, your home is `/home/labex`.

This separation between system space and user space is a core part of Linux organization. As a beginner, it is useful to think of `/home` as the area where ordinary users do most of their daily work, while many top-level directories outside `/home` belong more to the system itself.

Think of this as **"My Documents"** or your own **bedroom**. You can do whatever you want here—create files, download messy data, reorganize folders—without affecting the rest of the system.

Let's see who has a user folder on this system:

```bash
ls /home
```

You should see `labex`.

There is a special shortcut for "My Home Directory": the tilde symbol (`~`). Whenever you see `~`, read it as "My Home".

Let's list the contents of your home using this shortcut:

```bash
ls ~
```

You will likely see a `project` folder.

To summarize:

- `ls /` shows the **System** (Root).
- `ls ~` shows **Your Stuff** (Home).

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have just completed a tour of the Linux file system.

In this lab, you learned:

- **The Tree Structure**: Linux files are organized in a single tree starting from Root (`/`).
- **The Root (`/`)**: The top of the hierarchy.
- **`/bin`**: The **Toolbox** where commands live.
- **`/etc`**: The **Settings** area for configurations.
- **`/home`**: Your **Personal Room** for files.

You also learned that **commands are just files** and **settings are just text**. This transparency is what makes Linux so powerful. In the next labs, you will learn how to create and move things within your home directory.

