# Environment Variables in Linux

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Free |
| Content here | Full |
| In courses | Linux for Noobs |
| Skills | Environment Variables, Environment Variables, Variable Assignment, Quoting, Output Redirection, Command Lookup, Script Execution, Configuration Files |
| Lab page | [https://labex.io/labs/linux-environment-variables-in-linux-385274](https://labex.io/labs/linux-environment-variables-in-linux-385274) |

> Learn shell-variable scope, exported environments, standard variables, PATH lookup, startup-file persistence, and safe cleanup through observable experiments.

## Steps

1. Introduction
2. Create and Expand a Shell Variable *(checked)*
3. Observe Child-Process Inheritance *(checked)*
4. Inspect Standard Environment Variables *(checked)*
5. Extend PATH with a Personal Command *(checked)*
6. Persist Settings for Future Zsh Sessions *(checked)*
7. Summary

---

## 1. Introduction

The **shell** is the program that reads the commands you type in the terminal. It can store a piece of text under a name, like `course_name` for a course title. A running program can also receive named settings in its **environment**. For example, `HOME=/home/labex` gives a program the home directory under the name `HOME`.

You will try three ways to use these settings. First, store a value for commands you type in the current shell. Next, use `export` to share a setting with a program the shell starts. Finally, save settings in a startup file that Zsh reads when it opens. Along the way, you will use `PATH`, the list of folders the shell searches for commands, to run your own script by name.

## 2. Create and Expand a Shell Variable

In this step, you will create a shell variable and observe how quoting affects expansion.

A shell variable pairs a name with a value inside the current shell. Assignment syntax has no spaces around `=`. Quoting the value preserves the embedded space:

```bash
cd /home/labex/project/environment-lab
course_name="Linux for Noobs"
```

Prefixing the name with `$` asks the shell to **expand** it to its value:

```bash
echo "$course_name"
```

Double quotes let the shell look up `$course_name` and pass the whole title as one piece of text. Single quotes pass the characters `$course_name` as written.

In each `printf` command, the first quoted part is the output pattern. `%s` inserts the next piece of text, and `\n` moves the output to a new line. Run both commands to compare the value with the literal variable name.

```bash
printf 'double: %s\n' "$course_name"
printf 'single: %s\n' '$course_name'
```

The first command prints `double: Linux for Noobs`. The second prints `single: $course_name`. In the next command, `course=` is literal text before the inserted value. The `>` operator saves the line to a file, and `cat` displays it.

```bash
printf 'course=%s\n' "$course_name" > shell-variable.txt
cat shell-variable.txt
```

This variable exists only in the current shell unless it is exported.

*This step is checked by the lab.*

## 3. Observe Child-Process Inheritance

In this step, you will compare an ordinary shell variable with an exported variable inside a child process.

A **process** is a running instance of a program. When your terminal shell starts a separate program, such as the Bash script below, that program runs as a **child process** of the shell. The child starts with a copy of the shell's exported settings. This is how a program can read a setting such as `HOME` without you passing it on the command line.

In the workspace, set `local_message` for the current shell and use `export` to make `SHARED_MESSAGE` available to programs the shell starts.

```bash
cd /home/labex/project/environment-lab
local_message="visible only in this shell"
export SHARED_MESSAGE="visible in child processes"
```

Create a script that looks up both variables. The `<<'EOF'` line tells `cat` to copy the following lines into the file up to the line containing only `EOF`. Quoting the first `EOF` keeps the variable expressions intact so Bash looks them up when the script runs. In each expression, `:-<missing>` supplies the text `<missing>` if the variable has no value.

```bash
cat > inspect-child.sh <<'EOF'
#!/bin/bash
printf 'local=%s\n' "${local_message:-<missing>}"
printf 'shared=%s\n' "${SHARED_MESSAGE:-<missing>}"
EOF
chmod +x inspect-child.sh
```

Run it and redirect the output to a file, then display the file. Keeping these as separate commands makes it clear which action runs the child process and which action inspects the saved result:

```bash
./inspect-child.sh > child-environment.txt
cat child-environment.txt
```

The script prints `local=<missing>` because `local_message` belongs to the shell where you typed it. It prints `shared=visible in child processes` because `export` put `SHARED_MESSAGE` in the environment the script received. Use `env` to list the exported settings and `grep` to select the line that begins with `SHARED_MESSAGE=`.

```bash
env | grep '^SHARED_MESSAGE='
```

*This step is checked by the lab.*

## 4. Inspect Standard Environment Variables

In this step, you will inspect standard variables that describe your account, working directory, terminal, and command search path.

Linux shells normally provide useful standard variables:

- `HOME` is your home directory.
- `USER` is your account name.
- `SHELL` is your configured login shell.
- `PWD` tracks the current working directory.
- `PATH` lists command-search directories separated by colons.
- `TERM` describes terminal capabilities to interactive programs.

Display selected values with `printenv`, which reads exported variables by name:

```bash
printenv HOME USER SHELL PWD TERM
```

`PATH` is easier to read with one folder per line. The pipe `|` sends the printed value to `tr`, which replaces each colon with a newline.

```bash
printf '%s\n' "$PATH" | tr ':' '\n'
```

Save `HOME` and `USER` in a report. The first `%s` inserts `$HOME`, the second inserts `$USER`, and each `\n` ends its line.

```bash
cd /home/labex/project/environment-lab
printf 'HOME=%s\nUSER=%s\n' "$HOME" "$USER" > standard-environment.txt
cat standard-environment.txt
```

*This step is checked by the lab.*

## 5. Extend PATH with a Personal Command

In this step, you will add a personal executable directory to `PATH` and run a command by name from another directory.

When you type the name of an external command, the shell searches the directories in `PATH` from left to right. Adding a folder for your own programs lets you run them by name even when your working directory is somewhere else.

Create a command named `course-status`:

```bash
mkdir -p "$HOME/bin"
cat > "$HOME/bin/course-status" <<'EOF'
#!/bin/bash
echo "Linux learning environment is ready"
EOF
chmod +x "$HOME/bin/course-status"
```

Append the directory to the current `PATH`. Keeping `$PATH` preserves access to standard commands:

```bash
export PATH="$PATH:$HOME/bin"
```

Ask the shell which file it will execute, then run the command from a different directory:

```bash
command -v course-status
cd /tmp
course-status
```

Save its output in the lab workspace:

```bash
course-status > /home/labex/project/environment-lab/path-command.txt
```

*This step is checked by the lab.*

## 6. Persist Settings for Future Zsh Sessions

In this step, you will save settings so Zsh can load them each time you open a terminal.

The `export PATH=...` command you ran in Step 4 changed the current shell and the settings it can pass to programs it starts. To make your command available in a later terminal too, save the instruction in a **startup file**. The LabEx Terminal uses Zsh, which runs the commands in `~/.zshrc` whenever an interactive Zsh shell starts.

Below, `>>` appends the marked block to `~/.zshrc`. When Zsh reads the block, it sets `PROJECT_DIR` to your project folder and adds your personal command folder to the existing `PATH`.

```bash
cat >> "$HOME/.zshrc" <<'EOF'
## LABEX_ENV_LAB_START
export PROJECT_DIR="$HOME/project"
export PATH="$PATH:$HOME/bin"
## LABEX_ENV_LAB_END
EOF
```

The `source` command reads a file in the current shell. Reload `.zshrc` now so you can use its settings without closing the Terminal:

```bash
source "$HOME/.zshrc"
```

Confirm that the reloaded variable is available:

```bash
printf 'PROJECT_DIR=%s\n' "$PROJECT_DIR"
```

You should see `PROJECT_DIR=/home/labex/project`. You can also check that a newly started interactive Zsh can see both settings. In `zsh -ic`, `-i` requests an interactive shell so `.zshrc` is read, and `-c` supplies the command that shell should run. Redirect its two output lines into `future-shell.txt`, then inspect the file:

```bash
zsh -ic 'printf "PROJECT_DIR=%s\n" "$PROJECT_DIR"; command -v course-status' > /home/labex/project/environment-lab/future-shell.txt
cat /home/labex/project/environment-lab/future-shell.txt
```

The first line should show `/home/labex/project`; the second should show `/home/labex/bin/course-status`.

Finally, learn the difference between current state and persistent configuration. Create and remove a temporary environment variable:

```bash
export TEMP_NOTE="remove me"
printenv TEMP_NOTE
unset TEMP_NOTE
printenv TEMP_NOTE
```

The final `printenv` produces no output and returns a nonzero status because the name no longer exists. `unset` removes the name from the current shell. If a name is still defined in a startup file, a future shell will recreate it until that configuration line is removed.

*This step is checked by the lab.*

## 7. Summary

Use an ordinary variable such as `course_name` when you need a value in the current shell. Use `export` when a program you start needs to read that value. The child script showed the difference by printing `<missing>` for the ordinary variable and the text you assigned to `SHARED_MESSAGE` for the exported one.

Use `~/.zshrc` when you want a new interactive Zsh to apply a setting automatically. In this lab, it adds your personal command folder to `PATH` so you can run `course-status` by name. Use `unset` to remove a temporary variable from the current shell.

