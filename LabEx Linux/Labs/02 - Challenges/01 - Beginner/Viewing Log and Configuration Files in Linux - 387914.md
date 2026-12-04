# Viewing Log and Configuration Files in Linux

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | File Viewing, Log Viewing, Terminal File Editing |
| Lab page | [https://labex.io/labs/linux-viewing-log-and-configuration-files-in-linux-387914](https://labex.io/labs/linux-viewing-log-and-configuration-files-in-linux-387914) |

> Learn essential Linux command-line skills for efficiently viewing and navigating text files, including system logs and configuration files. Practice using commands like cat, more, and less to extract critical information from various file types.

## Steps

1. Introduction
2. Master the Art of Text Viewing *(checked)*
3. Summary

---

## 1. Introduction

In the world of Linux system administration, efficiently viewing and navigating text files is a crucial skill. This challenge will test your ability to use three fundamental text-viewing commands in Linux: `cat`, `more`, and `less`. These commands are essential tools for any Linux user or administrator, allowing you to quickly inspect file contents, scroll through large files, and search for specific information.

Imagine you're a junior system administrator tasked with reviewing some important log files and configuration files on a Linux server. Your senior administrator has left you a series of tasks to complete using these text-viewing commands. Are you up for the challenge?

## 2. Master the Art of Text Viewing

### Tasks

1. Use the `cat` command to display the contents of the file `/home/labex/project/system_overview.txt`. Copy the last line of the output into a file named `/home/labex/project/answer1.txt`.
2. Use the `more` command to view the contents of the file `/home/labex/project/large_log.txt` and find the line containing the word "ERROR". Copy this entire line into a file named `/home/labex/project/answer2.txt`.

### Requirements

- All commands must be executed in the `/home/labex/project` directory.
- For Task 1, use `cat` to view the file and manually copy the last line to `answer1.txt`.
- For Task 2, you must use the search functionality within `more` to find the "ERROR" line.

### Example

Here's an example of what your terminal interactions might look like:

```bash
cat answer1.txt
░░░░░░░░░░░░░░░░░
```

```bash
cat answer2.txt
░░░░░ ERROR ░░░░░
```

### Hints

- Right-click on the Desktop Interface to copy and paste text.
- Or, use `touch` to create the file and `echo` to add the last line, if you're familiar with these commands.
- For Task 2, the `more` command is only for locating the line. Use any command to move the log line to `answer2.txt`.

*This step is checked by the lab.*

## 3. Summary

In this challenge, you've practiced using three essential Linux text-viewing commands: `cat`, `more`, and `less`. These commands are crucial for efficiently navigating and inspecting text files in a Linux environment. You've learned how to quickly display file contents with `cat`, scroll through larger files with `more`, and perform more advanced navigation and searching with `less`. These skills will prove invaluable in your journey as a Linux user or system administrator, enabling you to quickly access and analyze text-based information on your systems.

