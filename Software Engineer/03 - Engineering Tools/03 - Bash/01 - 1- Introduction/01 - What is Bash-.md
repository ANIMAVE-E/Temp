# What is Bash?

*Bash › 1: Introduction*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/what-is-bash

Open a terminal on almost any Linux machine and you are handed a blinking cursor. Something is sitting there waiting for you to type. That something is usually Bash.

Bash is a program. That is the whole trick to understanding it. It is not the terminal, not the operating system, and not a magical window into the computer. It is a program whose job is to read what you type and run other programs on your behalf.

---

## 1. What Bash Actually Does

Bash is a **shell**, the layer between you and the operating system. The name is an acronym for Bourne Again Shell, a pun on the older Bourne shell it replaced.

Its loop is simple and never changes. Print a prompt. Wait for a line. Work out which program you meant and what arguments to pass it. Ask the kernel to run it. Show you the output. Print the prompt again.

![The Bash read find run and print loop](../images/what-is-bash/1785477405353-736122273.png)

Every single thing you do at the command line is that loop repeating.

> **Definition**
> 
> A shell is a program that reads commands from a user and arranges for them to be run. Bash is one specific shell and it is the default on most Linux distributions.

---

## 2. A Real-Life Analogy

Bash is a receptionist at a large office.

You do not wander the building looking for the right department. You tell the receptionist what you need. They know where everyone sits, walk your request over, and bring the answer back.

When you type `ls`, Bash knows that `ls` lives at `/bin/ls`, starts it, and hands you what it printed. You never had to know where it was. And just like a receptionist can be replaced without changing the company, Bash can be swapped for another shell without changing Linux underneath.

---

## 3. Two Ways to Use It

Bash runs in two modes, and they are the same program doing the same thing at different speeds.

![Interactive use and script use running through the same Bash](../images/what-is-bash/1785477405353-659474199.png)

- **Interactive**: you type one command, see the result, decide what to do next. This is the terminal you already know.
- **Scripted**: you put a list of commands in a file and hand the file to Bash. It runs them top to bottom without waiting for you.

The important detail: a script is nothing more than the commands you would have typed anyway. There is no separate scripting language to learn first. Anything that works when you type it works in a file, and vice versa.

```bash
# typed one at a time in the terminal
mkdir backup
cp *.txt backup/
echo "Done"

# the exact same three lines, saved as backup.sh and run with: bash backup.sh
```

---

## 4. Why It Is Worth Learning

The honest answer is repetition.

The first time you copy some files and rename them, doing it by hand is fine. The fiftieth time, it is a waste of an afternoon and you will make a mistake somewhere around the thirtieth. A five-line Bash script does it in a second, the same way, every time.

There is also a place where you have no alternative. On a server there is no desktop and no file manager. If you want to deploy something, read logs, or find out why a service died at 3am, the shell is the only interface there is.

---

## 5. Bash Is More Than a Command Runner

Running programs is the visible part. Bash also has the machinery of a real programming language: variables, conditionals, loops, functions, arrays.

That is what turns a list of commands into something useful. A script can check whether a file exists before touching it, loop over every file in a folder, stop early when something fails, and take arguments so it works on different inputs. The rest of this course is about those pieces.

```bash
# not just commands in a row, this one makes a decision
if [ -f config.json ]; then
    echo "Config found, starting up"
else
    echo "No config file, stopping"
    exit 1
fi
```

---

## 6. Where It Runs

Bash is the default shell on most Linux distributions, ships with macOS (in an older version, with Zsh now the default), and runs on Windows through WSL.

This reach is the practical reason to learn Bash rather than a newer shell. A Bash script written on your laptop will run on a Linux server, in a Docker container, and inside a CI pipeline without changes. Very few skills transfer that cleanly.

---

