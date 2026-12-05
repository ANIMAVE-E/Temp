# Linux File Scrolling

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Viewing, Directory Navigation, Terminal Sessions, Text Pattern Searching, Command Pipelines |
| Lab page | [https://labex.io/labs/linux-linux-file-scrolling-271333](https://labex.io/labs/linux-linux-file-scrolling-271333) |

> In this lab, you will learn how to effectively navigate and search within Linux files using the `more` command. Explore basic and advanced navigation techniques, and discover how to integrate `more` with other commands for enhanced file viewing within a Docker environment.

## Steps

1. Introduction
2. Introduction to the more Command *(checked)*
3. Basic Navigation in more *(checked)*
4. Advanced Navigation and Searching *(checked)*
5. Using more with Other Commands *(checked)*
6. Summary

---

## 1. Introduction

The `more` command is an essential Linux utility for viewing text files in a terminal environment. It allows you to navigate through files one screen at a time, making it easier to read large documents without overwhelming your terminal with text.

In this lab, you will learn how to use the `more` command to view and navigate through files efficiently. You will create text files of varying sizes and use different navigation techniques to move through the content. Understanding how to scroll through files is a fundamental skill for anyone working with Linux systems, whether for viewing configuration files, examining log files, or reading documentation.

By the end of this lab, you will be able to create text files, view them using the `more` command, and employ various keyboard shortcuts to navigate through the content effectively. These skills will serve as a foundation for more advanced file viewing and text processing techniques in Linux.

## 2. Introduction to the more Command

In this step, you will learn about the basic functionality of the `more` command and how to use it to view file contents.

First, ensure you are in the project directory:

```bash
cd ~/project
```

Let's create a simple text file called `sample.txt` with some content to view:

```bash
echo "This is line 1 of our sample file." > sample.txt
echo "This is line 2 of our sample file." >> sample.txt
echo "This is line 3 of our sample file." >> sample.txt
echo "This is line 4 of our sample file." >> sample.txt
echo "This is line 5 of our sample file." >> sample.txt
```

The `>` symbol creates a new file or overwrites an existing file, while the `>>` symbol appends content to an existing file.

Now, let's view the content of this file using the `more` command:

```bash
more sample.txt
```

You should see output similar to this:

```
This is line 1 of our sample file.
This is line 2 of our sample file.
This is line 3 of our sample file.
This is line 4 of our sample file.
This is line 5 of our sample file.
```

Since this is a small file, all the content fits on one screen. Press the `q` key to exit the `more` command and return to the terminal prompt.

The `more` command is particularly useful for viewing larger files that do not fit on a single screen. In the next step, you will learn how to navigate through larger files.

*This step is checked by the lab.*

## 3. Basic Navigation in more

When viewing larger files with the `more` command, you need to know how to navigate through the content. In this step, you will create a larger file and learn the basic navigation commands.

First, let's create a larger file with multiple lines:

```bash
for i in {1..30}; do
  echo "This is line $i of our larger test file. You will need to scroll to see all content." >> ~/project/large_file.txt
done
```

This loop creates a file with 30 lines of text. Now, open the file using the `more` command:

```bash
more ~/project/large_file.txt
```

When viewing a file with `more`, the following keyboard shortcuts are useful:

- Press the `SPACE` key to move forward one screenful of text
- Press the `b` key to move backward one screenful of text
- Press the `ENTER` key to move forward one line at a time
- Press `q` to quit and return to the command prompt

Try using the `SPACE` key to scroll down through the file until you reach the end. Then press `q` to exit.

Now, open the file again and practice moving through it using different commands:

```bash
more ~/project/large_file.txt
```

Use the `SPACE` key to scroll down, then try using the `b` key to scroll back up. Press the `ENTER` key several times to move down one line at a time. When you are finished exploring, press `q` to exit.

These basic navigation commands allow you to efficiently move through files of any size using the `more` command.

*This step is checked by the lab.*

## 4. Advanced Navigation and Searching

In this step, you will learn more advanced techniques for navigating and searching within files using the `more` command.

Let's create a structured file that we can use to practice searching and advanced navigation:

```bash
cat > ~/project/document.txt << EOF
CHAPTER 1: INTRODUCTION TO LINUX
================================

Linux is an open-source operating system kernel that was created by Linus Torvalds in 1991.
It is widely used in servers, desktops, mobile devices, and embedded systems.
Linux distributions combine the Linux kernel with other software to create complete operating systems.

CHAPTER 2: BASIC COMMANDS
========================

Here are some basic Linux commands:
- ls: List directory contents
- cd: Change directory
- pwd: Print working directory
- cp: Copy files and directories
- mv: Move or rename files and directories
- rm: Remove files and directories

CHAPTER 3: FILE VIEWING
======================

There are several commands for viewing files in Linux:
- cat: Display the entire contents of a file
- more: View file contents one screen at a time
- less: Similar to more but with more features
- head: Display the beginning of a file
- tail: Display the end of a file

CHAPTER 4: TEXT PROCESSING
=========================

Linux provides powerful tools for text processing:
- grep: Search for patterns in files
- sed: Stream editor for filtering and transforming text
- awk: Pattern scanning and processing language
- sort: Sort lines of text files
- uniq: Report or omit repeated lines
EOF
```

Now, open the file with the `more` command:

```bash
more ~/project/document.txt
```

When using `more`, you can search for specific text by typing a forward slash `/` followed by your search term. Let's search for the word "commands":

1. Press the `/` key
2. Type `commands`
3. Press `ENTER`

The cursor will move to the first occurrence of "commands". To find the next occurrence, press the `n` key.

Another useful feature is the ability to jump to a specific line number. For example, to jump to line 15:

1. Type `15`
2. Press `g`

This will take you directly to line 15 of the file.

You can also display the current line number by pressing `=` while in the `more` command.

Practice these advanced navigation techniques:

1. Search for "Linux" using `/Linux`
2. Jump to line 20 using `20g`
3. Display the current line number using `=`
4. Find the next occurrence of "Linux" using `n`

When you are finished exploring, press `q` to exit.

These advanced navigation and search capabilities make the `more` command a powerful tool for examining large text files efficiently.

*This step is checked by the lab.*

## 5. Using more with Other Commands

The `more` command becomes even more powerful when combined with other Linux commands. In this step, you will learn how to use `more` with commands like `cat`, `grep`, and others through pipes.

First, let's create a log file with various types of entries:

```bash
cat > ~/project/system.log << EOF
[2023-05-01 08:00:12] INFO: System startup completed
[2023-05-01 08:15:45] WARNING: High CPU usage detected (85%)
[2023-05-01 08:30:22] INFO: Backup process started
[2023-05-01 08:45:18] ERROR: Backup failed - insufficient disk space
[2023-05-01 09:00:33] INFO: Disk cleanup initiated
[2023-05-01 09:10:56] INFO: 2GB of temporary files removed
[2023-05-01 09:15:27] WARNING: Memory usage high (75%)
[2023-05-01 09:30:45] INFO: System update available
[2023-05-01 09:45:12] INFO: Update download started
[2023-05-01 10:00:39] ERROR: Update installation failed - connection lost
[2023-05-01 10:15:22] INFO: Retry update installation
[2023-05-01 10:30:08] INFO: Update completed successfully
[2023-05-01 10:45:51] WARNING: Network latency issues detected
[2023-05-01 11:00:14] INFO: System scan started
[2023-05-01 11:15:33] INFO: No malware detected
[2023-05-01 11:30:47] INFO: User john logged in
[2023-05-01 11:45:09] ERROR: Permission denied for user john to access /admin
[2023-05-01 12:00:25] INFO: User john logged out
EOF
```

Now, let's explore different ways to combine `more` with other commands using pipes. A pipe (`|`) takes the output of one command and uses it as the input for another command.

1. Filter the log for WARNING and ERROR entries, then view with `more`:

```bash
grep -E "WARNING|ERROR" ~/project/system.log | more
```

This command searches for lines containing either "WARNING" or "ERROR" and then displays the results one page at a time using `more`.

2. Display the file with line numbers and view with `more`:

```bash
cat -n ~/project/system.log | more
```

The `cat -n` command displays the file with line numbers, and then `more` allows you to scroll through the output.

3. View a specific portion of the file using `head` and `more`:

```bash
head -n 10 ~/project/system.log | more
```

This displays only the first 10 lines of the file through `more`.

4. Start viewing the file from a specific line using the `+` option:

```bash
more +5 ~/project/system.log
```

This opens the file and starts displaying from line 5.

These examples demonstrate how the `more` command can be combined with other commands to filter, format, and display text files in various ways. This flexibility makes it a valuable tool for examining and analyzing text data in Linux.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned how to use the `more` command to view and navigate through text files in a Linux terminal. The key skills you have acquired include:

1. Basic usage of the `more` command to view file contents one screen at a time
2. Navigation techniques such as moving forward with SPACE, backward with 'b', and line by line with ENTER
3. Advanced features like searching for text patterns using '/' and jumping to specific lines with line numbers followed by 'g'
4. Combining `more` with other Linux commands using pipes to filter and format text output

These file viewing skills are essential for anyone working with Linux systems. Whether you are examining configuration files, reading log files, or browsing documentation, the ability to navigate efficiently through text files is a fundamental skill that will save you time and make your work more productive.

As you continue your Linux journey, you might also want to explore the `less` command, which provides even more advanced features for viewing and navigating through text files.

