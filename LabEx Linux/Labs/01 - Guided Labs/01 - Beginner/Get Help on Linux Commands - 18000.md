# Get Help on Linux Commands

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Free |
| Content here | Full |
| In courses | Linux for Noobs |
| Skills | Command Help, Command Lookup |
| Lab page | [https://labex.io/labs/linux-get-help-on-linux-commands-18000](https://labex.io/labs/linux-get-help-on-linux-commands-18000) |

> Learn how to identify commands, read quick usage text, navigate manual pages, and discover commands by topic without memorizing every option.

## Steps

1. Introduction
2. Identify What a Command Name Means *(checked)*
3. Read Quick Help and Usage Syntax *(checked)*
4. Navigate a Manual Page *(checked)*
5. Discover Commands by Topic *(checked)*
6. Summary

---

## 1. Introduction

Experienced Linux users do not memorize every command and option. They know how to ask the system what a name means, find a short usage summary, open complete documentation, and search manuals by topic.

This lab follows directly from basic file operations. You will investigate familiar commands such as `cd`, `ls`, and `cp`, then save small evidence files under `/home/labex/project/command-help`. By the end, unfamiliar syntax will be a documentation question rather than a roadblock.

## 2. Identify What a Command Name Means

In this step, you will distinguish shell builtins, aliases, and executable files before choosing the right help source.

Enter the lab workspace:

```bash
cd /home/labex/project/command-help
```

Some commands are built into the shell because they must change the shell itself. Ask the shell what `cd` is:

```bash
type cd
```

You should see output containing:

```text
cd is a shell builtin
```

Other names may be aliases—short replacements configured by the shell—or external programs stored as files. Inspect `ls`:

```bash
type ls
```

Depending on the shell configuration, the output may identify an alias or an executable path. Use `type -a` to show every matching form the shell can find:

```bash
type -a ls
```

`command -V` provides another readable description:

```bash
command -V cp
```

`command -v` prints the command or path the shell would actually choose:

```bash
command -v cp
```

Save a short classification report. The first `>` creates or replaces the report; each later `>>` appends another command's output without erasing earlier lines:

```bash
type cd > command-types.txt
type ls >> command-types.txt
command -V cp >> command-types.txt
```

```bash
cat command-types.txt
```

The report should identify `cd` as a builtin and describe both `ls` and `cp`. Knowing the command type helps because shell builtins use shell-specific documentation, while external programs commonly support `--help` and manual pages.

*This step is checked by the lab.*

## 3. Read Quick Help and Usage Syntax

In this step, you will use builtin help and `--help`, then learn how to read common notation in a usage line.

Because `cd` is a shell builtin, ask Bash for its documentation. The lab terminal uses Zsh, and `help` is a Bash builtin rather than a standalone command, so invoke Bash explicitly:

```bash
bash -c 'help cd'
```

The first line begins with a usage pattern similar to `cd [-L|[-P ...]] [dir]`. You do not need to understand every option yet. Focus on the structure: the command name comes first, and items in square brackets are optional.

External programs often support `--help`. The complete `ls` help is long, so this is the course's first deliberate use of a **pipeline**. A pipe is written as `|`. The command on the left writes normal output, and the command on the right receives that output as its input. Here, `head -n 8` keeps only the first eight lines:

```bash
ls --help | head -n 8
```

The first line has this general form:

```text
Usage: ls [OPTION]... [FILE]...
```

`[OPTION]...` means zero or more options. `[FILE]...` means zero or more file or directory arguments. The brackets describe the syntax; you do not type them literally.

Check quick help for copying:

```bash
cp --help | head -n 8
```

Save the first few lines from both commands with section labels. `>` starts a new file, while `>>` appends each following section:

```bash
echo "=== ls ===" > quick-help.txt
ls --help | head -n 3 >> quick-help.txt
echo "=== cp ===" >> quick-help.txt
cp --help | head -n 3 >> quick-help.txt
```

```bash
cat quick-help.txt
```

This small file is not a replacement for the full help text; it proves that you can find and recognize command usage lines.

*This step is checked by the lab.*

## 4. Navigate a Manual Page

In this step, you will use the interactive `man` viewer and learn what manual sections mean.

Open the manual page for `ls`:

```bash
man ls
```

The manual opens in a pager, usually `less`. Practice these keys inside the viewer:

- **Down Arrow**: move down one line;
- **Space**: move forward one screen;
- **b**: move backward one screen;
- type `/sort` and press Enter: search forward for `sort`;
- **n**: move to the next match;
- **q**: quit and return to the shell prompt.

The heading usually shows `LS(1)`. The number is a manual section. Section 1 contains ordinary user commands; other sections cover system calls, library functions, configuration formats, and administration commands.

Use `man -f` for a one-line description, also known as a “whatis” lookup:

```bash
man -f ls
```

Save a non-interactive excerpt of the same manual page. Read this pipeline from left to right: `-P cat` makes `man` print instead of opening a pager, `col -b` removes terminal-formatting control characters, `head -n 20` keeps twenty lines, and `>` stores the final stream:

```bash
man -P cat ls | col -b | head -n 20 > ls-man-excerpt.txt
```

```bash
cat ls-man-excerpt.txt
```

You should see the manual heading, name, synopsis, and beginning of the description. This confirms that interactive and non-interactive views come from the same documentation.

*This step is checked by the lab.*

## 5. Discover Commands by Topic

In this step, you will use `apropos` when you know the task but not the command name.

`apropos` searches the short descriptions stored in the manual database. Search for password-related documentation:

```bash
apropos password | head -n 15
```

Each result contains a manual name, its section in parentheses, and a short description. One result should describe `passwd`.

Search for file-related topics:

```bash
apropos file | head -n 20
```

Broad keywords return many results. A more specific phrase can be more useful:

```bash
apropos "copy files"
```

You can also filter a broad result. The `-i` option makes `grep` ignore letter case, while `-m 5` stops after five matching lines:

```bash
apropos file | grep -i -m 5 'copy'
```

Save the full password search so it can be examined later:

```bash
apropos password > password-topics.txt
```

```bash
grep -E '^passwd|change.*password' password-topics.txt | head
```

When `apropos` finds nothing on a newly installed system, the manual database may need `sudo mandb`. This lab prepared the database automatically, but remembering that relationship makes the tool easier to troubleshoot elsewhere.

*This step is checked by the lab.*

## 6. Summary

You learned a repeatable help strategy: use `type` or `command -V` to identify a name, shell-specific help such as Bash's `help` or a program's `--help` for quick syntax, `man` for complete documentation, and `apropos` when you know the topic but not the command. These tools remove the need to memorize every option and prepare you to investigate unfamiliar commands throughout the rest of the course.

