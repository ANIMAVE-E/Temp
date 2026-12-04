# Basic File Operations in Linux

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 50 min |
| Access | Free |
| Content here | Full |
| In courses | Linux for Noobs |
| Skills | Directory Navigation, Filesystem Paths, Terminal Sessions, Directory Listing, File Viewing, Directory Creation, File Creation, Output Redirection, Glob Patterns, File Copying, File Moving and Renaming, File Removal, Process Signals |
| Lab page | [https://labex.io/labs/linux-basic-file-operations-in-linux-18001](https://labex.io/labs/linux-basic-file-operations-in-linux-18001) |

> Learn how Linux paths, directories, files, listings, wildcards, copy, move, removal, and terminal shortcuts fit together in one safe workspace.

## Steps

1. Introduction
2. Locate Your Working Directory *(checked)*
3. Navigate with Relative Paths *(checked)*
4. Inspect Directory Contents *(checked)*
5. Create Directories and Files *(checked)*
6. Select Names with Wildcards *(checked)*
7. Copy, Move, and Remove Files Safely *(checked)*
8. Work Faster with Terminal Shortcuts *(checked)*
9. Summary

---

## 1. Introduction

Linux organizes data as a tree of directories and files. Commands operate on locations in that tree, so reliable file work begins with three questions: Where am I? What is here? Which path identifies the item I want?

This lab builds those ideas gradually in `/home/labex/project/file-basics`. You will navigate with absolute and relative paths, inspect visible and hidden entries, create files and directories, select names with wildcards, and safely copy, move, and remove practice files. The final step introduces terminal shortcuts that make these operations faster without changing their meaning.

## 2. Locate Your Working Directory

In this step, you will connect the terminal prompt to the directory where commands operate.

The shell always has a current working directory. Relative paths start from that directory, so checking your location prevents many beginner mistakes. Move to this lab's workspace using its complete path:

```bash
cd /home/labex/project/file-basics
```

A path beginning with `/` is an **absolute path**. It starts at the filesystem root and identifies the same location regardless of where you began.

Print the working directory:

```bash
pwd
```

You should see:

```text
/home/labex/project/file-basics
```

Save that location as evidence. The `>` operator redirects the output into `starting-location.txt`; because the output goes to the file, nothing is printed this time:

```bash
pwd > starting-location.txt
```

Read the file to confirm what was saved:

```bash
cat starting-location.txt
```

The terminal screen and the file should show the same absolute path.

*This step is checked by the lab.*

## 3. Navigate with Relative Paths

In this step, you will move through neighboring directories using relative paths and the special names `.` and `..`.

Return to the workspace if necessary:

```bash
cd /home/labex/project/file-basics
```

List its visible entries:

```bash
ls
```

You should see `path-map` and `starting-location.txt`. Enter `path-map` using a **relative path**—a path interpreted from the current directory:

```bash
cd path-map
```

```bash
pwd
```

Now enter `north` and read its reference file:

```bash
cd north
```

```bash
cat reference.txt
```

The output is `north reference`. The name `..` means the parent directory, one level above the current location:

```bash
cd ..
```

Move from `path-map` into its `south` child:

```bash
cd south
```

```bash
cat reference.txt
```

The name `.` means the current directory. Save the current absolute location into the lab root by combining `pwd` with a relative destination that climbs two levels:

```bash
pwd > ../../relative-location.txt
```

Return directly to the lab root with its absolute path:

```bash
cd /home/labex/project/file-basics
```

```bash
cat relative-location.txt
```

The saved path should end with `/path-map/south`. You have used both relative movement and an absolute return path.

*This step is checked by the lab.*

## 4. Inspect Directory Contents

In this step, you will use `ls` options to reveal hidden names and file details.

Run a plain listing in the lab root:

```bash
cd /home/labex/project/file-basics
```

```bash
ls
```

Linux normally hides names that begin with a dot. The `-a` option means “all” and includes those entries:

```bash
ls -a
```

You should now see `.practice-note`, along with `.` for the current directory and `..` for its parent.

The `-l` option produces a **long listing** with permissions, owner, size, time, and name:

```bash
ls -l
```

Combine the options to inspect all entries in long form:

```bash
ls -la
```

Each output line begins with a type and permission field. A leading `d` identifies a directory; a leading `-` identifies a regular file. Permissions are taught in depth later.

Save the names, including hidden entries. `ls` already displays them alphabetically in this controlled workspace, so no additional sorting command is needed yet:

```bash
ls -A > all-names.txt
```

Unlike `-a`, `-A` omits the special `.` and `..` entries while retaining other hidden names. Display the result:

```bash
cat all-names.txt
```

The list should include `.practice-note`, `path-map`, and the files created in earlier steps.

*This step is checked by the lab.*

## 5. Create Directories and Files

In this step, you will create a small project tree and place text inside regular files.

`mkdir` creates a directory. Its `-p` option also creates missing parent directories, so one command can build a nested path:

```bash
cd /home/labex/project/file-basics
```

```bash
mkdir -p workspace/docs workspace/logs
```

This creates `workspace` plus its `docs` and `logs` children. Inspect the result:

```bash
find workspace -maxdepth 2 -type d
```

`touch` creates an empty file when the name does not exist. Create two files at once:

```bash
touch workspace/docs/guide.txt workspace/logs/app.log
```

Write content to the guide. A single `>` replaces the destination with the command's output:

```bash
echo "Linux file practice" > workspace/docs/guide.txt
```

Append a second line with `>>`, which preserves existing content:

```bash
echo "Paths make locations predictable" >> workspace/docs/guide.txt
```

Read the complete file:

```bash
cat workspace/docs/guide.txt
```

You should see both lines in their original order. The empty `app.log` also exists, ready for later wildcard practice.

*This step is checked by the lab.*

## 6. Select Names with Wildcards

In this step, you will create groups of files and select them by filename patterns.

Move into the logs directory:

```bash
cd /home/labex/project/file-basics/workspace/logs
```

Brace expansion generates several literal names before the command runs. Create numbered logs:

```bash
touch app{1..3}.log worker{1..2}.log notes.txt
```

The shell expands `{1..3}` into `1 2 3`, so `app{1..3}.log` becomes three arguments.

A wildcard is different: it matches names that already exist. `*` matches any sequence of characters:

```bash
ls *.log
```

The output includes every name ending in `.log`, but not `notes.txt`.

The `?` wildcard matches exactly one character. List only the numbered `app` logs:

```bash
ls app?.log
```

The shell expands filename patterns in alphabetical order. `printf` prints each expanded name on its own line, and `>` saves those lines:

```bash
printf '%s\n' *.log > matched-logs.txt
```

```bash
cat matched-logs.txt
```

The saved list should contain `app.log`, `app1.log`, `app2.log`, `app3.log`, `worker1.log`, and `worker2.log`. Quoting `*.log` would prevent wildcard expansion, so the pattern is intentionally unquoted here.

*This step is checked by the lab.*

## 7. Copy, Move, and Remove Files Safely

In this step, you will compare the effects of `cp`, `mv`, and `rm` before using them in the following challenge.

Return to the workspace directory:

```bash
cd /home/labex/project/file-basics/workspace
```

`cp SOURCE DESTINATION` creates another file while leaving the source in place. Make a backup copy of the guide:

```bash
cp docs/guide.txt docs/guide-backup.txt
```

Confirm that the two files have identical content. `cmp` compares two files byte for byte. It prints nothing when they match; an error message would mean they differ:

```bash
cmp docs/guide.txt docs/guide-backup.txt
```

`mv SOURCE DESTINATION` relocates or renames an item. Move the backup into the workspace root and give it a clearer name:

```bash
mv docs/guide-backup.txt archived-guide.txt
```

List both locations:

```bash
ls docs
```

```bash
ls
```

You should see `guide.txt` under `docs` and `archived-guide.txt` in the current directory.

`rm` permanently removes a named file; there is normally no terminal recycle bin. Remove only the disposable notes file:

```bash
rm logs/notes.txt
```

List the directory again to make the deletion observable:

```bash
ls logs
```

`notes.txt` should no longer appear. The original guide and its moved copy remain available, while the one explicitly named disposable file is gone.

*This step is checked by the lab.*

## 8. Work Faster with Terminal Shortcuts

In this step, you will practice four terminal controls that reduce typing and help recover from a command that keeps running.

First enter the documents directory:

```bash
cd /home/labex/project/file-basics/workspace/docs
```

Run a command you will reuse:

```bash
cat guide.txt
```

Press the **Up Arrow** once. The previous `cat guide.txt` command should reappear at the prompt. Press Enter to run it again. Command recall avoids retyping and still lets you edit the recalled line before execution.

Next type `cat g` without pressing Enter, then press **Tab**. Because only `guide.txt` matches, the shell should complete the filename. Press Enter to run the completed command.

Now start a command that waits continuously:

```bash
tail -f /dev/null
```

`tail -f` follows a file and waits for new data. `/dev/null` never provides useful lines, so the command appears to sit silently. Press **Ctrl+C** to send an interrupt and return to the prompt. This is the standard first response when a foreground command should stop.

Press **Ctrl+L** to clear old output from the visible screen. Like `clear`, this does not delete files or command history.

Create a completion marker after returning to the prompt:

```bash
echo "Shortcuts practiced" > /home/labex/project/file-basics/shortcuts-complete.txt
```

```bash
cat /home/labex/project/file-basics/shortcuts-complete.txt
```

The marker confirms that you successfully regained the prompt after the interactive practice.

*This step is checked by the lab.*

## 9. Summary

You learned how the working directory and paths control file operations. You navigated with absolute and relative paths, inspected hidden entries and metadata, created a directory tree and text files, selected names with wildcards, and compared copying, moving, and permanent removal. You also practiced command recall, Tab completion, `Ctrl+C`, and `Ctrl+L`. The next lab teaches how to find reliable help when an unfamiliar command or option appears.

