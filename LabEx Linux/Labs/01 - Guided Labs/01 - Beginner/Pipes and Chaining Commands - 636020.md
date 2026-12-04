# Pipes and Chaining Commands

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Pipelines, Text Counting, Text Pattern Searching, Directory Listing, File Viewing |
| Lab page | [https://labex.io/labs/pipes-and-chaining-commands-636020](https://labex.io/labs/pipes-and-chaining-commands-636020) |

> In this lab, you will learn how to connect Linux commands using pipes. You will practice chaining tools like ls, wc, and grep to perform powerful data processing tasks efficiently.

## Steps

1. Introduction
2. Pipe Output to Count Files *(checked)*
3. Pipe Text to Filter *(checked)*
4. Chain Multiple Pipes *(checked)*
5. Summary

---

## 1. Introduction

Imagine a factory assembly line. One machine cuts the wood, a conveyor belt moves it to the next machine which paints it.

In Linux, we have something similar called a **Pipe**. Represented by `|`, a pipe acts like that conveyor belt. It allows you to take the output of one command and feed it directly as input into another.

This allows you to connect simple tools to solve complex problems.

This idea is at the heart of classic Unix philosophy: instead of one giant command doing everything, you combine small tools that each do one job well.

In this lab, you will build your own data processing assembly lines using pipes.

## 2. Pipe Output to Count Files

Let's build a simple pipeline to count files.

We connect two tools:

1. `ls`: Generates the list of files.
2. `wc -l`: Counts lines.

Go to the data directory:

```bash
cd ~/project/data
```

Run this pipeline:

```bash
ls | wc -l
```

You should see `7`.

**How it worked**: The pipe `|` grabbed the list from `ls` and shoved it into `wc`. `wc` counted the lines and printed the result. You combined two simple tools to create a "File Counter"!

This is more powerful than it first appears. The shell is letting one command's standard output become another command's standard input without creating an intermediate file.

*This step is checked by the lab.*

## 3. Pipe Text to Filter

Now let's process text. We will read a file and filter for specific information.

We have a file `linux_info.txt`.

We can build a pipeline where `cat` reads the file and passes the text to `grep`.

Run this pipeline:

```bash
cat linux_info.txt | grep "Linux"
```

You should only see the lines containing the word "Linux".

**How it worked**: `cat` poured the file contents into the pipe. `grep` sat at the other end, filtering the stream and printing matching lines.

This is why pipes feel natural once you understand streams. Output is no longer "just text on the screen"; it is data that another command can receive and process.

*This step is checked by the lab.*

## 4. Chain Multiple Pipes

The real magic happens when you chain multiple pipes. The assembly line can be as long as you need!

Let's count *how many* lines contain the word "is".

We need a three-stage pipeline:

1. **Source**: Read the file (`cat`).
2. **Filter**: Keep lines with "is" (`grep`).
3. **Counter**: Count lines (`wc`).

Write this in one line:

```bash
cat linux_info.txt | grep "is" | wc -l
```

Run it. You should see `5`.

**Trace the data flow**: `cat` -> Pipe -> `grep` -> Pipe -> `wc` -> Screen.

This is why Linux is powerful. You don't need expensive software; you just connect simple tools!

As your skills grow, pipelines become a way of thinking. You stop asking, "Is there one command that does this whole task?" and start asking, "Which small commands can I connect to produce the result I want?"

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned to play the role of a data plumber using **Pipes (`|`)**:

- **Connecting Tools**: You learned that output from one command can become input for another.
- **Building Pipelines**: You chained commands like `ls`, `cat`, `grep`, and `wc` to create custom data processing streams.

This "Assembly Line" philosophy is at the heart of Linux. Small tools, loosely joined, can solve distinct problems.

