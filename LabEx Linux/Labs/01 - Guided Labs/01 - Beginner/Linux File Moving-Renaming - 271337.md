# Linux File Moving/Renaming

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Moving and Renaming, Directory Listing, Filesystem Paths, Glob Patterns |
| Lab page | [https://labex.io/labs/linux-linux-file-moving-renaming-271337](https://labex.io/labs/linux-linux-file-moving-renaming-271337) |

> In this lab, you'll learn how to move and rename files in Linux using the command line. You'll also explore using wildcards for bulk file organization. This hands-on experience will enhance your Docker skills by providing practical Linux file management techniques.

## Steps

1. Introduction
2. Setting Up Your Workspace *(checked)*
3. Moving and Renaming Files *(checked)*
4. Bulk File Organization with Wildcards *(checked)*
5. Summary

---

## 1. Introduction

The `mv` command is one of the most fundamental and versatile tools in the Linux command line environment. It allows users to move files and directories from one location to another, as well as rename them. Mastering this command is essential for effective file management in Linux systems.

In this lab, you will learn how to use the `mv` command to organize files within a directory structure representing a marine catalog system. You will practice creating directories, moving files between them, and renaming files to follow a consistent naming pattern.

By the end of this lab, you will be comfortable with the basic file organization operations in Linux, which are critical skills for any system administrator or developer working in Linux environments.

## 2. Setting Up Your Workspace

In this step, you will create a directory structure that represents different categories of marine life. This structure will help you organize files logically, making them easier to locate and manage.

First, navigate to your default working directory:

```bash
cd ~/project
```

Now, create a main directory called `coral_reefs` and three subdirectories within it using the `mkdir` command with the `-p` option. The `-p` option allows you to create parent directories if they don't exist:

```bash
mkdir -p coral_reefs/{anemones,fish,crustaceans}
```

The command above creates:

- A main directory named `coral_reefs`
- Three subdirectories inside `coral_reefs`: `anemones`, `fish`, and `crustaceans`

Next, create a sample file in each subdirectory using the `touch` command:

```bash
touch coral_reefs/anemones/anemone1.txt
touch coral_reefs/fish/clownfish1.txt
touch coral_reefs/crustaceans/crab1.txt
```

Alternatively, you can create all three files with a single command:

```bash
touch coral_reefs/{anemones/anemone1.txt,fish/clownfish1.txt,crustaceans/crab1.txt}
```

Let's verify what we've created so far. List the contents of the `coral_reefs` directory and its subdirectories:

```bash
ls -la coral_reefs/
ls -la coral_reefs/anemones/
ls -la coral_reefs/fish/
ls -la coral_reefs/crustaceans/
```

The output should show the directory structure you created with one text file in each subdirectory.

*This step is checked by the lab.*

## 3. Moving and Renaming Files

In this step, you will learn how to move a file from one directory to another and rename it in a single operation using the `mv` command.

The `mv` command has the following basic syntax:

```
mv [OPTIONS] source destination
```

Where:

- `source` is the file or directory you want to move
- `destination` is the new location and/or name for the file or directory

Let's say we need to move the `clownfish1.txt` file from the `fish` directory to the `anemones` directory because clownfish often live among anemones in nature. At the same time, we want to rename the file to use a more scientific classification name.

Execute the following command:

```bash
mv ~/project/coral_reefs/fish/clownfish1.txt ~/project/coral_reefs/anemones/amphiprioninae.txt
```

This command does two things simultaneously:

1. Moves the file from the `fish` directory to the `anemones` directory
2. Renames the file from `clownfish1.txt` to `amphiprioninae.txt`

Now, let's verify that the file has been moved and renamed correctly:

```bash
ls -la ~/project/coral_reefs/fish/
ls -la ~/project/coral_reefs/anemones/
```

You should see that:

- `clownfish1.txt` is no longer in the `fish` directory
- There is now a file named `amphiprioninae.txt` in the `anemones` directory

The `mv` command is powerful because it can perform both operations (moving and renaming) with a single command, saving you time and effort in file management tasks.

*This step is checked by the lab.*

## 4. Bulk File Organization with Wildcards

In this step, you will learn how to move multiple files at once using wildcards with the `mv` command. This technique is extremely useful when you need to organize large numbers of files efficiently.

First, let's create an `archive` directory within the `coral_reefs` directory to store our files:

```bash
mkdir ~/project/coral_reefs/archive
```

Now, let's use wildcards to move all text files that have names ending with "1.txt" into the archive directory. In Linux, the asterisk (\*) symbol is a wildcard that can match any number of characters.

Execute the following command:

```bash
mv ~/project/coral_reefs/*/*1.txt ~/project/coral_reefs/archive/
```

Let's break down this command:

- `~/project/coral_reefs/*` matches all subdirectories in the `coral_reefs` directory
- `/*1.txt` matches all files ending with "1.txt" in those subdirectories
- `~/project/coral_reefs/archive/` is the destination directory where all matching files will be moved

To verify that the files have been moved correctly, list the contents of the archive directory and the other directories:

```bash
ls -la ~/project/coral_reefs/archive/
ls -la ~/project/coral_reefs/anemones/
ls -la ~/project/coral_reefs/fish/
ls -la ~/project/coral_reefs/crustaceans/
```

You should see that:

- The archive directory now contains `anemone1.txt` and `crab1.txt`
- The original directories no longer contain these files
- The `amphiprioninae.txt` file remains in the `anemones` directory because it doesn't match the pattern "\*1.txt"

Using wildcards with the `mv` command is a powerful technique for batch file organization. It allows you to specify patterns to match multiple files and move them all with a single command, significantly improving your efficiency when managing files in Linux.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have learned essential Linux file management skills using the `mv` command. Here is a summary of what you accomplished:

1. Created a structured directory hierarchy to organize files by category
2. Used the `mv` command to move a file from one directory to another while simultaneously renaming it
3. Applied wildcards with the `mv` command to perform bulk file organization tasks

These skills are fundamental for anyone working with Linux systems, as efficient file management is crucial for maintaining organized and accessible data structures. The `mv` command is versatile and can handle both simple and complex file operations, making it an indispensable tool in your Linux command line toolkit.

Some key points to remember:

- The basic syntax of the `mv` command is `mv [OPTIONS] source destination`
- You can move and rename a file in a single operation
- Wildcards like `*` allow you to perform operations on multiple files matching a pattern
- Always verify your operations after executing commands to ensure the expected results

As you continue to work with Linux, these file organization skills will become second nature, allowing you to maintain clean and well-structured file systems with minimal effort.

