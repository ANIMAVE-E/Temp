# Linux find Command: File Searching

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | File Searching, File Metadata, Directory Navigation, Glob Patterns, Command Execution |
| Lab page | [https://labex.io/labs/linux-linux-find-command-file-searching-219191](https://labex.io/labs/linux-linux-find-command-file-searching-219191) |

> This tutorial provides an introduction to the find command in Linux, a versatile utility for searching and locating files and directories based on various criteria.

## Steps

1. Introduction
2. Getting Started with find *(checked)*
3. Searching for Multiple File Types *(checked)*
4. Finding Files by Size *(checked)*
5. Finding Recently Modified Files *(checked)*
6. Executing Commands on Found Files *(checked)*
7. Summary

---

## 1. Introduction

In this lab, you will embark on a journey as a digital detective, learning to use the powerful `find` command in Linux. The `find` command is an essential tool for locating files and directories based on various criteria. By the end of this adventure, you'll be equipped with the skills to search through even the most complex file systems with ease. This lab is designed for beginners, so don't worry if you're new to Linux – we'll guide you through each step carefully.

## 2. Getting Started with find

Let's begin our detective work by understanding the basic usage of the `find` command. Imagine you're searching for a crucial piece of evidence in a digital crime scene.

First, let's navigate to our investigation headquarters. In Linux, we use the `cd` command to change directories. Type the following command and press Enter:

```bash
cd /home/labex/project
```

This command moves you to the `/home/labex/project` directory, which will be our working directory for this lab. If you're curious about where you are at any time, you can use the `pwd` command to print your current working directory.

Now, let's use the `find` command to locate a file named "clue.txt":

```bash
find . -name "clue.txt"
```

Let's break down this command:

- `find` is the command we're using
- `.` tells `find` to start searching from the current directory
- `-name "clue.txt"` tells `find` to look for a file exactly named "clue.txt"

After running this command, you should see output like this:

```
./evidence/clue.txt
```

This output tells us that a file named "clue.txt" was found in the "evidence" subdirectory of our current location. The `./` at the beginning of the path means "starting from the current directory".

If you don't see any output, don't worry! It just means the file wasn't found in the current directory or its subdirectories. In a real investigation, this might mean you need to look elsewhere for your clue. You could try searching from a different directory or check if you typed the filename correctly.

*This step is checked by the lab.*

## 3. Searching for Multiple File Types

As our investigation deepens, we need to locate multiple types of evidence files. In this step, we'll learn how to use the `find` command with wildcards to search for files with different extensions.

Let's use the `find` command to search for files with both .txt and .log extensions:

```bash
find . -name "*.txt" -o -name "*.log"
```

Let's break down this new, more complex command:

- `find .` is the same as before, telling `find` to start from the current directory
- `-name "*.txt"` looks for any file ending with .txt
- `-o` means "or" in find command syntax
- `-name "*.log"` looks for any file ending with .log

The `*` is a wildcard character that matches any number of characters. So `*.txt` matches any file ending with .txt, regardless of what comes before it. This is very useful when you're not sure of the exact filename but know its extension.

After running this command, you should see output similar to this:

```
./evidence/clue.txt
./evidence/new_lead.txt
./logs/system.log
./logs/recent_activity.log
./notes/interview.txt
```

This output shows us all the .txt and .log files in our current directory and its subdirectories. Each line is the path to a file that matches our search criteria.

If you see different files or fewer files, don't be concerned. The important thing is that you see both .txt and .log files in the output. The actual files might vary depending on your specific setup.

*This step is checked by the lab.*

## 4. Finding Files by Size

In our next step, we'll search for large files that might contain important data. Large files could be databases, archives, or other substantial pieces of evidence in our investigation.

Let's find all files larger than 1 megabyte:

```bash
find . -type f -size +1M
```

Let's break down this command:

- `find .` is our familiar starting point
- `-type f` tells `find` to look only for regular files (not directories or other special types)
- `-size +1M` specifies that we want files larger than 1 megabyte

The `+` before `1M` means "greater than". If we wanted files exactly 1 megabyte, we'd use `1M`, and for files less than 1 megabyte, we'd use `-1M`. You can also use other size units like `k` for kilobytes or `G` for gigabytes.

After running this command, you should see output like:

```
./evidence/large_file.dat
```

This output shows us that there's one file larger than 1 megabyte in our investigation directory. The `.dat` extension often indicates a data file, which could be significant in our investigation.

If you don't see any output, don't worry! It just means there are no files larger than 1 megabyte in the current directory and its subdirectories. In a real-world scenario, you might need to adjust the size parameter or look in different directories.

*This step is checked by the lab.*

## 5. Finding Recently Modified Files

As detectives, we're often interested in recent activity. In this step, we'll learn how to find files that have been modified recently, which could give us leads on the latest developments in our case.

Let's find files that have been modified in the last 24 hours:

```bash
find . -type f -mtime -1
```

Breaking down this command:

- `find .` and `-type f` we've seen before
- `-mtime -1` is new. It tells `find` to look for files modified less than 1 day ago

The `-mtime` option measures time in 24-hour increments. The `-1` means "less than 1 day ago". If we wanted files modified exactly 1 day ago, we'd use `-mtime 1`, and for files modified more than 1 day ago, we'd use `-mtime +1`.

After running this command, you might see output similar to:

```
./evidence/clue.txt
./evidence/large_file.dat
./evidence/new_lead.txt
./logs/system.log
./logs/recent_activity.log
./notes/interview.txt
```

This output shows us the files that have been modified in the last 24 hours. These could be our hottest leads! Each of these files might contain recent information crucial to our investigation.

If you don't see any output, it means no files have been modified in the last 24 hours. In a real investigation, this might suggest a period of inactivity, or it could mean we need to widen our search parameters.

*This step is checked by the lab.*

## 6. Executing Commands on Found Files

Now, let's combine our detective skills with some forensic analysis. We'll use the `find` command to locate all .txt files and then use the `cat` command to display their contents. This is like quickly scanning through all the text documents we've found for clues.

Here's the command:

```bash
find . -name "*.txt" -exec cat {} \;
```

This command looks complex, so let's break it down:

- `find . -name "*.txt"` we've seen before - it finds all .txt files
- `-exec cat {} \;` is new. It tells `find` to execute the `cat` command on each file it finds
  - `cat` is a command that displays the contents of a file
  - `{}` is a placeholder that `find` replaces with each filename it finds
  - `\;` marks the end of the `-exec` command

After running this command, you should see the contents of all .txt files, something like this:

```
The suspect was last seen wearing a red hat.
New lead: Check the security camera footage from the back alley.
Witness reported hearing a loud noise at approximately 10 PM.
```

Each block of text you see is the content of a different .txt file. This command allows us to quickly review the contents of all text files without having to open each one individually.

If you're wondering why we use `\;` at the end, it's to tell `find` where the command for `-exec` ends. Without it, `find` wouldn't know if we wanted to do more with the files.

*This step is checked by the lab.*

## 7. Summary

Congratulations, detective! In this lab, you've become proficient with the `find` command, a powerful tool in your Linux toolkit. You've learned how to:

1. Search for files by name
2. Find multiple file types using wildcards
3. Locate files based on size
4. Identify recently modified files
5. Execute commands on found files

These skills will serve you well in managing files, troubleshooting systems, and yes, even solving digital mysteries!

Additional `find` command options not covered in this lab include:

- `-user`: Find files owned by a specific user
- `-group`: Find files belonging to a specific group
- `-perm`: Find files with specific permissions
- `-maxdepth`: Limit the depth of directory traversal
- `-mindepth`: Start searching from a minimum depth
- `-empty`: Find empty files or directories
- `-newer`: Find files newer than a specified file

Remember, practice makes perfect. Feel free to experiment with these commands in different directories to become more comfortable with them. The more you use `find`, the more you'll discover its power and flexibility in helping you locate exactly what you need in a complex file system.

