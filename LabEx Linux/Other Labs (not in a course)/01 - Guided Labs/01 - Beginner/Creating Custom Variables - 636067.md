# Creating Custom Variables

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Variable Assignment, Environment Variables, Quoting, Parameter Expansion, Standard Streams, Terminal Sessions |
| Lab page | [https://labex.io/labs/linux-creating-custom-variables-636067](https://labex.io/labs/linux-creating-custom-variables-636067) |

> In this lab, you will learn how to create, use, and export custom environment variables in Linux. You will understand the difference between local and environment variables and how to pass data to child processes.

## Steps

1. Introduction
2. Create a Variable *(checked)*
3. Print Variable *(checked)*
4. Export Variable *(checked)*
5. Test in Child Shell *(checked)*
6. Summary

---

## 1. Introduction

In previous labs, we looked at existing variables like `User`. Now, let's create your own "sticky notes".

A variable is just a name that holds some text.

However, when you create a variable, it is **private** to your current shell. To share it with other programs, you must "export" it.

That distinction between a shell variable and an environment variable is one of the central ideas of this module. Not every variable automatically becomes part of the environment seen by child processes.

In this lab, you will:

- Create a variable `MYCAFE`.
- Read its content.
- "Export" it.
- Verify it works in a second shell.

## 2. Create a Variable

Let's create a variable called `MYCAFE` and set it to "espresso".

Creating a variable is like writing on a sticky note.

Run this:

```bash
MYCAFE="espresso"
```

**Important**: Do **not** use spaces around the `=` sign.

- Correct: `MYCAFE="espresso"`
- Wrong: `MYCAFE = "espresso"`

If you use spaces, the shell thinks `MYCAFE` is a command.

This is a good example of how shell syntax is sensitive to whitespace. In the shell, spaces are not just visual formatting; they often separate words and arguments with real meaning.

*This step is checked by the lab.*

## 3. Print Variable

Now, verify the value is stored.

To access the value, use a dollar sign `$`.

Run this:

```bash
echo $MYCAFE
```

Output:

```plaintext
espresso
```

If you omit the `$`, `echo` just prints the word "MYCAFE".

*This step is checked by the lab.*

## 4. Export Variable

Right now, `MYCAFE` is a **local** variable. It's like a note in your private notebook.

To share it with other programs, we must **export** it. This turns it into an **environment variable** (like posting it on a bulletin board).

You can think of export as telling the shell, "Include this variable when you launch child programs." Without export, the value stays local to the current shell only.

Run this:

```bash
export MYCAFE
```

Now, `MYCAFE` is passed down to any program you start from this shell.

*This step is checked by the lab.*

## 5. Test in Child Shell

Let's prove it works by starting a "child" shell.

1. Start a new `bash` session:

```bash
bash
```

You are now inside a new shell process.

2. Check if it knows `MYCAFE`:

```bash
echo $MYCAFE
```

Output:

```plaintext
espresso
```

It works! The child shell inherited the value.

Inheritance is the key word here. Child processes often begin with a copy of the parent's environment, which is why exported variables are such a common way to pass context to scripts and commands.

3. Exit the child shell and return to the parent:

```bash
exit
```

*This step is checked by the lab.*

## 6. Summary

In this lab, you practiced the lifecycle of a variable:

- **Creation**: `MYCAFE="espresso"` (No spaces!)
- **Reading**: `echo $MYCAFE` (Don't forget the `$`)
- **Sharing**: `export MYCAFE` (Making it public to child processes)

This mechanism is exactly how the system sets up your environment (`PATH`, `USER`, etc.) before you even log in!

