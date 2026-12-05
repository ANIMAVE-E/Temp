# The PATH Variable

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Environment Variables, Parameter Expansion, Command Lookup, Command Execution, Filesystem Paths |
| Lab page | [https://labex.io/labs/linux-the-path-variable-636070](https://labex.io/labs/linux-the-path-variable-636070) |

> In this lab, you will learn about the PATH environment variable in Linux. You will understand how the shell searches for executable commands and how to run scripts located in the current directory.

## Steps

1. Introduction
2. View $PATH *(checked)*
3. Locate Commands (which) *(checked)*
4. Execute Local Scripts (./) *(checked)*
5. Summary

---

## 1. Introduction

When you type a command like `ls`, how does the computer know where to find the `ls` program? It uses a "cheat sheet" called the **PATH**.

The **PATH** is a list of folders where the computer expects to find programs.

This variable is one of the most important pieces of shell behavior. It explains why you can type `ls` instead of `/bin/ls` every time.

In this lab, you will:

- View your `PATH`.
- Use `which` to locate programs.
- Learn why executing local scripts requires `./`.

## 2. View $PATH

First, let's look at this "cheat sheet".

The `PATH` variable is a list of folder names separated by colons (`:`). When you type a command, the shell checks each folder in order.

That search order matters. The shell usually stops at the first matching executable it finds, which is why the arrangement of PATH entries can affect which program actually runs.

Run this:

```bash
echo $PATH
```

Output (example):

```plaintext
/usr/local/bin:/usr/bin:/bin:/usr/games
```

You see paths like `/usr/bin`. Because these folders are in your PATH, you can run tools inside them just by typing their name.

*This step is checked by the lab.*

## 3. Locate Commands (which)

We can use the `which` command to ask the shell: "If I type `date`, which file will you run?"

Run this:

```bash
which date
```

Output:

```plaintext
/usr/bin/date
```

Since `/usr/bin` is in our `$PATH`, the shell finds it.

This is why "command not found" errors often point to a PATH problem, a missing program, or a typo. The shell only knows how to search the places PATH tells it about.

If you try to find `ls`, you might see an alias:

```bash
which ls
```

This often shows `alias ...`. To find the real file, use `-a`:

```bash
which -a ls
```

*This step is checked by the lab.*

## 4. Execute Local Scripts (./)

We created a script `hello.sh` in your current folder.

Try running it directly:

```bash
hello.sh
```

It fails: `command not found`.

**Why?**

Your current folder is **not** in the `$PATH` list. The shell doesn't look here automatically.

That default behavior is intentional and safer. If the current directory were searched automatically, you could accidentally run an unexpected script just because it happened to have the same name as a common command.

To run a program in your current folder, use `./` (dot slash):

```bash
./hello.sh
```

Output:

```plaintext
Hello from the script!
```

The dot `.` means "current directory". You are giving the exact location, so the shell doesn't need to search the PATH.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have learned how Linux finds commands. You have learned:

- **The PATH is a map**: It is a list of folders where the system looks for programs.
- **`which` locates programs**: It tells you exactly which file will be executed when you type a command.
- **Safety First**: The current folder is not in the PATH by default. You must use `./` to run scripts you have just created or downloaded in your current location.

This knowledge will save you from many "command not found" errors in the future!

