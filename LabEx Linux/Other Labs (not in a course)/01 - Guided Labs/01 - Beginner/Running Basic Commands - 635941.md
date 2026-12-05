# Running Basic Commands

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Execution, Time Synchronization, Command Lookup, Terminal Sessions |
| Lab page | [https://labex.io/labs/running-basic-commands-635941](https://labex.io/labs/running-basic-commands-635941) |

> In this lab, you will learn how to execute basic Linux commands, interpret success and failure messages, and manage your terminal session. This is a fundamental skill for navigating the Linux command line.

## Steps

1. Introduction
2. Check System Time *(checked)*
3. Understand Errors *(checked)*
4. Close the Session *(checked)*
5. Summary

---

## 1. Introduction

Welcome back! Now that you understand the terminal structure, it is time to start using it to execute commands.

Think of the terminal as an obedient assistant. You give it a command, and it does exactly what you ask—provided you ask correctly!

That last part is important. The terminal is precise rather than forgiving. If your command is correct, Linux will do exactly what you requested. If your command is misspelled or incomplete, Linux usually will not guess your intention. Learning to read both successful output and error messages is therefore part of learning Linux itself.

There is also an important conceptual shift here: a command is usually not "magic." In many cases, you are simply launching a small program that performs one job and then exits. This style comes from Unix, where tools were intentionally kept small and composable.

In this lab, you will:

1. **Ask for Information**: Execute the `date` command to check the system time.
2. **Make Mistakes**: Intentionally run a non-existent command to understand error messages.
3. **Say Goodbye**: Use the `exit` command to properly close your session.

These simple steps demonstrate the core cycle of using Linux: **Input -> Execution -> Output**.

Once you understand that cycle, most command-line work becomes less mysterious. The specific commands will change over time, but this basic pattern stays the same.

## 2. Check System Time

Let's start with a simple task: asking the computer for the current time. In Linux, we use the `date` command for this.

This is a good first example because it is safe, simple, and useful. Time appears in logs, schedules, backups, and automation. Even a basic command like `date` connects to real operational work.

Type `date` into the terminal and press **Enter**.

```bash
date
```

You should see output similar to this:

```plaintext
Wed Dec 17 09:07:12 CST 2026
```

This output shows the current Day, Month, Date, Time, Timezone, and Year.

The timezone part is especially important in real systems work. Logs, scheduled tasks, backups, and distributed systems all depend on time being interpreted correctly. Two servers can show the same clock time differently if their timezones differ.

### What Happened?

1. **Input**: You typed the name of a program (`date`).
2. **Execution**: The system found the `date` program and ran it.
3. **Output**: The program printed the time to the screen.
4. **Ready**: The prompt reappeared (`$`), indicating the system is ready for your next command.

This is the standard workflow for nearly all Linux commands.

Many beginners expect every command to behave like an app with buttons and windows. In the terminal, the normal pattern is simpler: run a program, read the output, then return to the prompt.

*This step is checked by the lab.*

## 3. Understand Errors

Now, let's see what happens when things go wrong. Don't worry—you cannot break the computer by typing incorrect commands!

Errors are not interruptions to learning; they are part of learning. Good Linux users are not people who never see errors. They are people who can read an error carefully and use it as a clue.

We will intentionally ask the computer to run a command that doesn't exist.

Type `foobar` (or any random word) and press **Enter**.

```bash
foobar
```

You will see an error message like this:

```plaintext
zsh: command not found: foobar
```

### Decoding the Error

This is a very common message. It breaks down as:

- **`zsh`**: The shell (your assistant) speaking.
- **`command not found`**: The core problem. It searched for the program but couldn't find it.
- **`foobar`**: The command you tried to run.

Behind the scenes, the shell usually searches through a list of directories where executable programs are expected to live. If it cannot find a matching program name in those places, you get a "command not found" message. Later, when you learn about environment variables, you will meet the `PATH` variable that controls this search behavior.

### Why is this important?

When you encounter this error, it usually means:

1. **Typo**: You misspelled the command (e.g., typing `dtae` instead of `date`).
2. **Missing Software**: The program isn't installed.

So, when you see "command not found," always check your spelling first!

Later, you will see other kinds of errors such as "permission denied" or "no such file or directory." Each message points to a different category of problem. Learning to distinguish them will save you a lot of time.

*This step is checked by the lab.*

## 4. Close the Session

You have successfully executed a command and analyzed an error. Now, it is time to close the session.

When working on remote servers, it is good practice to log out properly when finished.

This is partly about security and partly about clarity. Logging out cleanly reduces the chance of leaving an administrative session open or confusing yourself about which terminal is still active.

On shared or production systems, this habit is more than neatness. It is part of operational discipline. Good administrators keep track of when they are connected, to which machine, and with what level of privilege.

Type the `exit` command:

```bash
exit
```

**What to expect**:

- In a real server environment, this would close the window or disconnect the session.
- In the LabEx environment, this signals the end of your session.

*Note: If the terminal closes instantly or you see a message to reconnect, that's normal! It means the command worked.*

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have completed the basic check-up of your Linux environment.

In this lab, you learned:

- **Success**: How to run a valid command (`date`) and read its output.
- **Failure**: How to recognize a "command not found" error (usually just a typo!).
- **Closure**: How to properly end your session with `exit`.

You are now ready to start navigating the file system!

