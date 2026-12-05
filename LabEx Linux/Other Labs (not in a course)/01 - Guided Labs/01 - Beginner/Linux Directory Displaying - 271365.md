# Linux Directory Displaying

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, Filesystem Paths, Directory Creation |
| Lab page | [https://labex.io/labs/linux-linux-directory-displaying-271365](https://labex.io/labs/linux-linux-directory-displaying-271365) |

> In this lab, you will learn how to display and navigate directories in Linux using Docker. You'll understand the pwd command, create and navigate to new directories, and return to the home directory. This hands-on experience will enhance your Linux command-line skills.

## Steps

1. Introduction
2. Understanding the pwd Command *(checked)*
3. Creating and Navigating to a New Directory *(checked)*
4. Returning to the Home Directory *(checked)*
5. Summary

---

## 1. Introduction

In this lab, you will learn how to navigate through the Linux file system by using basic directory commands. Understanding how to determine your current location and move between directories is an essential skill for anyone working with Linux operating systems. The primary focus will be on using the `pwd` command to display your current directory, creating directories with `mkdir`, and changing directories with the `cd` command. These fundamental navigation skills form the foundation for almost all work in the Linux command line interface.

## 2. Understanding the pwd Command

The `pwd` command stands for "print working directory." This command is essential for navigation as it displays the full path of the directory you are currently in. Think of it as your GPS for the Linux file system.

When using the Linux terminal, it is important to always know which directory you are working in before executing commands. Without this information, you might perform operations in the wrong location, potentially causing errors or unintended effects.

To use the `pwd` command, simply type it in the terminal and press Enter:

```bash
pwd
```

When you execute this command, you should see output similar to:

```
/home/labex/project
```

This output shows your current location in the file system. In this case, you are in the `project` directory, which is inside the `labex` directory, which is inside the `home` directory. The `/` at the beginning represents the root directory, and each subsequent `/` separates directory names in the path.

Take a moment to understand this output, as knowing your current location is the first step in navigating the Linux file system effectively.

*This step is checked by the lab.*

## 3. Creating and Navigating to a New Directory

Now that you understand how to check your current location, let's learn how to create a new directory and navigate to it. These operations use the `mkdir` (make directory) and `cd` (change directory) commands.

### Creating a New Directory

To create a new directory, use the `mkdir` command followed by the directory name. Let's create a directory called `strategy`:

```bash
mkdir ~/project/strategy
```

In this command:

- `mkdir` is the command to create a directory
- `~/project/strategy` is the path where we want to create the directory
- `~` is a shortcut that represents your home directory (`/home/labex`)

After running this command, no output is displayed, which is normal for Linux commands that complete successfully.

### Navigating to the New Directory

Now that we have created the `strategy` directory, let's navigate to it using the `cd` command:

```bash
cd ~/project/strategy
```

Again, there's no output when the command completes successfully. But how do we verify that we've actually changed directories? This is where our `pwd` command from Step 1 becomes useful:

```bash
pwd
```

The output should now show:

```
/home/labex/project/strategy
```

This confirms that we have successfully navigated to the new directory. The path now includes `strategy` at the end, indicating that this is our current working directory.

Creating and navigating directories is a fundamental skill when working with the Linux file system. You'll use these commands frequently in your Linux journey.

*This step is checked by the lab.*

## 4. Returning to the Home Directory

In Linux, the home directory is your personal space in the file system. It's where your personal files and configurations are stored. Being able to return to your home directory quickly is an important navigation skill.

There are multiple ways to navigate to your home directory from anywhere in the file system:

1. Using `cd` with the tilde (`~`) symbol:

   ```bash
   cd ~
   ```

2. Or even simpler, just using `cd` without any arguments:

   ```bash
   cd
   ```

Both commands will take you to your home directory (`/home/labex`). Let's use the first method:

```bash
cd ~
```

After executing this command, let's verify our location using the `pwd` command:

```bash
pwd
```

You should now see:

```
/home/labex
```

This output confirms that you have successfully returned to your home directory.

The ability to quickly return to your home directory is useful when you need a known starting point for navigation, or when you need to access files that are stored relative to your home directory.

In Linux, the concept of the home directory is important for organizing personal files and configurations. Each user has their own home directory, providing separation and privacy between different users on the same system.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned essential Linux file system navigation commands that serve as the foundation for working in the command line environment. Here's a recap of what you've accomplished:

1. You used the `pwd` (print working directory) command to display your current location in the file system. This command is crucial for maintaining awareness of where you are when executing other commands.

2. You created a new directory using the `mkdir` command, demonstrating how to organize files and directories in a Linux system.

3. You navigated between directories using the `cd` (change directory) command, moving into a specific directory and then returning to your home directory.

These basic navigation skills are used constantly when working with Linux systems. Understanding how to check your location, create new directories, and move between directories is fundamental for efficient command line operation. As you continue your Linux journey, these commands will become second nature, allowing you to focus on more complex tasks.

