# Linux Command Locating

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Lookup, Filesystem Paths, Exit Status, File Searching |
| Lab page | [https://labex.io/labs/linux-linux-command-locating-271443](https://labex.io/labs/linux-linux-command-locating-271443) |

> In this lab, you will learn how to locate Linux commands using `which`, `whereis`, and understand command not found scenarios. Explore locating multiple commands and alternative command paths in a Docker environment.

## Steps

1. Introduction
2. Basics of Command Locating with which *(checked)*
3. Locating Multiple Commands *(checked)*
4. Understanding Command Not Found Scenarios *(checked)*
5. Exploring Alternatives with whereis *(checked)*
6. Summary

---

## 1. Introduction

The Linux operating system comes with a vast array of commands that help users perform various tasks. As you work with Linux, it is important to know not just how to use these commands, but also where they are located in the system. This knowledge can be crucial for troubleshooting, system configuration, and understanding how Linux organizes executable files.

In this lab, you will learn how to locate commands in Linux using the `which` command. This tool helps identify the exact location of executable files that are invoked when you run a command in the terminal. You will explore how to use `which` for single commands, multiple commands, and understand what it means when a command cannot be located.

By the end of this lab, you will have a solid understanding of command locating in Linux, which is a fundamental skill for any Linux user or administrator.

## 2. Basics of Command Locating with which

In Linux, when you type a command in the terminal, the system searches for that command in directories listed in your PATH environment variable. The `which` command helps you locate where exactly an executable program is stored.

Let us first navigate to our project directory:

```bash
cd ~/project
```

Now, let us use the `which` command to find the location of a common command like `ls`, which is used to list directory contents:

```bash
which ls
```

When you run this command, you should see an output like:

```
/usr/bin/ls
```

This output tells you that the `ls` command executable is located at `/usr/bin/ls`. This means when you type `ls` in your terminal, the system runs the executable file at this location.

Understanding the location of commands is useful for several reasons:

- It helps you verify that you are using the correct version of a command
- It is essential when troubleshooting command-related issues
- It is useful when writing shell scripts that need absolute paths

Let us try another example with the `pwd` command, which shows your current working directory:

```bash
which pwd
```

You should see output similar to:

```
/usr/bin/pwd
```

The `which` command only finds executable programs that are in your PATH. It will not locate shell built-in commands (like `cd`) or aliases that you might have set up.

*This step is checked by the lab.*

## 3. Locating Multiple Commands

The `which` command can locate multiple executables in a single command. This is useful when you want to check the locations of several commands at once, saving you time from typing multiple commands.

Let us try finding the locations of multiple commands at once:

```bash
which ls pwd cat
```

This will output the paths for each of these commands, such as:

```
/usr/bin/ls
/usr/bin/pwd
/usr/bin/cat
```

Each line shows the absolute path to the respective command executable.

If you try to locate a shell built-in command or a command that does not exist, `which` might not return any result for that specific command. For example:

```bash
which cd
```

You might not see any output because `cd` is a shell built-in command, not an executable file in your PATH.

Let us try with a mix of other common commands:

```bash
which find grep sed
```

You should see output showing the paths of these common text processing utilities:

```
/usr/bin/find
/usr/bin/grep
/usr/bin/sed
```

This demonstrates how you can efficiently check multiple commands at once using the `which` command.

*This step is checked by the lab.*

## 4. Understanding Command Not Found Scenarios

Not all commands you try to locate with `which` will be found. This can happen for several reasons:

1. The command does not exist on your system
2. The command exists but is not in your PATH
3. The command is a shell built-in or an alias

Let us explore these scenarios.

First, let us try to locate a command that likely does not exist on your system:

```bash
which nonexistentcommand
```

You should see no output or an error message indicating that the command was not found:

```
which: no nonexistentcommand in (/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin)
```

Now, let us check a shell built-in command:

```bash
which cd
```

As mentioned earlier, you might not see any output because `cd` is a shell built-in command, not an executable file.

To check if a command is a shell built-in, you can use the `type` command:

```bash
type cd
```

You should see output like:

```
cd is a shell builtin
```

Let us try another example with the `alias` command, which is also a shell built-in:

```bash
type alias
```

The output should confirm that `alias` is a shell built-in command:

```
alias is a shell builtin
```

Understanding these scenarios is important when troubleshooting command-related issues or when working in different Linux environments where commands might be installed in non-standard locations.

*This step is checked by the lab.*

## 5. Exploring Alternatives with whereis

While `which` is useful for finding executables in your PATH, Linux provides other commands for locating files. One such command is `whereis`, which can find the binary, source, and manual page files for a command.

Let us use `whereis` to get more information about the `ls` command:

```bash
whereis ls
```

You should see output similar to:

```
ls: /usr/bin/ls /usr/share/man/man1/ls.1.gz
```

This output tells you:

- The location of the `ls` executable: `/usr/bin/ls`
- The location of the manual page for `ls`: `/usr/share/man/man1/ls.1.gz`

Let us try another example with the `grep` command:

```bash
whereis grep
```

You might see output like:

```
grep: /usr/bin/grep /usr/share/man/man1/grep.1.gz
```

The `whereis` command is especially useful when you need more than just the executable location. For instance, when you want to read documentation or find source files.

To summarize the difference between `which` and `whereis`:

- `which` only shows the location of the executable in your PATH
- `whereis` shows the locations of the executable, source files, and manual pages

Both commands are valuable tools for locating commands in Linux, with each serving slightly different purposes.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned essential skills for locating commands in the Linux operating system:

1. You started with the basics of using the `which` command to find the location of executable files in your PATH.
2. You discovered how to locate multiple commands simultaneously with a single `which` command.
3. You explored what happens when commands cannot be found and learned to distinguish between executable files and shell built-ins.
4. You learned about the `whereis` command as an alternative that provides more comprehensive information about command locations.

These skills form a fundamental part of Linux command-line knowledge and will help you:

- Troubleshoot command-related issues
- Understand how the Linux system organizes executables
- Write more effective shell scripts
- Navigate the Linux file system with greater confidence

Command locating is a small but important aspect of Linux system administration and usage. As you continue to work with Linux, these skills will become second nature and serve as building blocks for more advanced operations.

