# Understanding the Current Working Directory

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Filesystem Paths, Filesystem Hierarchy, Directory Navigation |
| Lab page | [https://labex.io/labs/understanding-the-current-working-directory-635942](https://labex.io/labs/understanding-the-current-working-directory-635942) |

> In this lab, you will master the fundamental concept of the current working directory in Linux. You will learn how to identify your current location in the filesystem and navigate to different directories using absolute paths.

## Steps

1. Introduction
2. Check Current Location *(checked)*
3. Change Directory *(checked)*
4. Verify the Change *(checked)*
5. Summary

---

## 1. Introduction

Welcome back! In previous labs, you learned to run simple commands. Now, it is time to explore the space around you.

Imagine the Linux file system as a giant office building with thousands of rooms (directories). When you use the terminal, you are always standing inside **one** specific room. This is your **Current Working Directory**.

This idea sounds simple, but it is one of the most important concepts in the entire course. Many commands operate on "the current place" unless you tell them otherwise. If you do not understand where you are, later commands can feel unpredictable.

Linux also organizes data in a very Unix-like way: instead of separate drive letters like `C:` or `D:`, it presents one unified directory tree that starts at `/`. That design is part of why paths and navigation matter so much in Linux.

Just like in a real building, if you want to find a file or run a program, you need to know:

1. **Where am I right now?**
2. **How do I get to where I want to go?**

In this lab, you will learn the art of navigation:

1. **Find your location** using the `pwd` command.
2. **Move to a new room** using the `cd` command.
3. **Verify your move** by checking your surroundings.

## 2. Check Current Location

First, let's answer the question: "Where am I?"

In Linux, we use the `pwd` command, which stands for **P**rint **W**orking **D**irectory. It displays the full path to your current location, starting from the root of the file system.

The word **directory** means the same thing as **folder**. Linux documentation often says "directory," while desktop interfaces often say "folder." In this course, you should treat those terms as interchangeable.

Historically, "directory" is the older Unix term, which is why you will keep seeing it in command names like `pwd` and `cd`. Even when Linux systems have graphical desktops, the command-line vocabulary still comes from that Unix heritage.

Type `pwd` and press **Enter**.

```bash
pwd
```

You will see something like:

```plaintext
/home/labex/project
```

### Understanding the Path

This output is an **Absolute Path**. It tells you exactly where you are in the hierarchy:

- **`/`**: The Root (the main entrance of the building).
- **`home`**: The floor for user accounts.
- **`labex`**: Your personal room.
- **`project`**: The specific closet you are standing in right now.

Think of it as the address: *Root Building -> Home Floor -> LabEx Room -> Project Closet*.

An address is a good way to think about paths in Linux. Commands often need either your current address or the address of the file or directory you want to reach.

*This step is checked by the lab.*

## 3. Change Directory

Now that we know where we are, let's move somewhere else. We will go to the `/tmp` directory.
`/tmp` is a special folder for temporary files—like a scratchpad that gets wiped clean when the computer restarts.

To move, we use the `cd` command, which stands for **C**hange **D**irectory.

Unlike commands such as `date` or `whoami`, `cd` changes the shell's context. After you run it, later commands are executed from your new location. That is why navigation commands matter so much.

The `/tmp` directory is a common Unix and Linux convention. Programs often use it to store short-lived working files, caches, or intermediate data. You should think of it as temporary workspace rather than a permanent home for important files.

Type the command followed by the destination:

```bash
cd /tmp
```

### Determining Success

Unlike `pwd`, `cd` usually doesn't print anything if it works. In Linux, **no news is good news**. If you don't see an error message, it means you have successfully moved.

### Why /tmp?

We used a forward slash `/` at the beginning (`/tmp`). This tells the system: "Start looking from the very top (Root) of the building." This is called using an **Absolute Path**.

The key idea is that an absolute path means the same thing no matter where you are currently standing. It is a fixed address.

*This step is checked by the lab.*

## 4. Verify the Change

You believe you have moved, but let's verify it. There are two ways to do this.

**1. Check the Prompt**

The command prompt usually updates to show your location.

This is another example of the prompt being useful background information instead of decoration. It quietly reflects changes in your working context.

- **Before**: It likely said `project/`.
- **After**: It should now say `tmp/` or `/tmp`.

**2. Ask `pwd`**

This is the most reliable method.

```bash
pwd
```

Output:

```plaintext
/tmp
```

Congratulations! You have officially moved from `/home/labex/project` to `/tmp`.

If this still feels abstract, that is fine. The key lesson is that the shell always has a current location, and you can both inspect and change it.

That single idea will support many later skills: opening files, copying files, creating directories, editing configurations, and running scripts all become easier once location feels natural.

*This step is checked by the lab.*

## 5. Summary

In this lab, you mastered the first steps of navigation:

- **`pwd`**: Your GPS. It tells you exactly where you are.
- **`cd`**: Your legs. It moves you from one place to another.
- **Absolute Paths**: Addressing a location starting from the root (`/`), like giving a full postal address.

Now that you can move to a specific address, the next logical step is learning how to give directions relative to where you are standing (e.g., "go next door" instead of "go to 123 Main St"). We will cover that in the next lab!

