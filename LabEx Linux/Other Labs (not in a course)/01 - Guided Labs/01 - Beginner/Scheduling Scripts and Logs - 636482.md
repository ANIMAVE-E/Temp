# Scheduling Scripts and Logs

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Redirection, Output Redirection, Terminal File Editing, Time Synchronization, Script Execution, Log Viewing |
| Lab page | [https://labex.io/labs/scheduling-scripts-and-logs-636482](https://labex.io/labs/scheduling-scripts-and-logs-636482) |

> In this lab, you will learn how to prepare scripts for automation by adding logging capabilities. You will modify a script to append output to a log file and add timestamps to track execution history.

## Steps

1. Introduction
2. Append Output to a Log File *(checked)*
3. Add Timestamps *(checked)*
4. Verify Log History *(checked)*
5. Summary

---

## 1. Introduction

Imagine you have a robot that cleans your house while you are asleep. Since you are sleeping, you can't see the robot working. When you wake up, how do you know if it actually cleaned, or if it got stuck under the sofa?

The answer is: You ask the robot to keep a **Diary**.

In Linux, automated scripts often run in the background or from schedulers where nobody is watching the terminal. That means screen output is not enough. To keep track of what happened, we write output to a **log file** instead.

This is one of the simplest but most valuable automation habits. A script without logs can fail silently. A script with logs leaves evidence.

In this lab, you will:

1. **Divert Output**: Teach a script to write to a file instead of the screen.
2. **Add Integrity**: Use the Append operator to add new entries without deleting old ones.
3. **Add Timestamps**: Ensure every diary entry has a date and time.

## 2. Append Output to a Log File

Standard scripts chirp their output to the screen immediately. This is like talking to someone face-to-face. But if no one is listening (which is the case for automated scripts), the words are lost forever.

We need to capture these words into a file. We will use the redirect operators.

This connects directly to an earlier shell idea: commands normally write to standard output, and redirection changes where that output goes. Logging is just a practical use of that same mechanism in automation.

- `>` (Overwrite): "Erase the diary and start a new page." (Bad for history)
- `>>` (Append): "Go to the next blank line and write there." (Good for history!)

Let's look at the simple script we have prepared:

```bash
cat myscript.sh
```

It just says "The script is running". If you run it now (`./myscript.sh`), it prints to the screen.

Let's change it to write to a diary called `script.log`.

Open the script:

```bash
nano myscript.sh
```

Change the line to use the `>>` operator.
**Pro Tip**: When writing logs, always use the **Absolute Path** (full address), like `/home/labex/project/script.log`. This ensures the diary doesn't get lost in random folders if the script runs from a different location.

That absolute-path habit matters because scheduled jobs often run with a different working directory than the one you expect in an interactive shell. A script that writes to `script.log` with no path may create the file in the wrong place.

Your file should look like this:

```bash
#!/bin/bash
echo "The script is running" >> /home/labex/project/script.log
```

Save and Exit.

Now, run the script:

```bash
./myscript.sh
```

**Silence.**

The script ran, but it didn't say anything to you. It whispered into the diary instead.

Check the diary:

```bash
cat script.log
```

You should see the message safely stored inside.

*This step is checked by the lab.*

## 3. Add Timestamps

A diary entry describing "What happened" is useless if it doesn't say "When it happened". If your script runs every day for a year, your log file will just have 365 identical lines saying "The script is running".

We need to add a timestamp. Linux has a command called `date` that prints the current time. We will redirect that into the log file too.

This is the beginning of **observability**: leaving enough evidence behind that a human can reconstruct what happened later. Even very simple timestamps dramatically improve your ability to troubleshoot automated jobs.

Open `myscript.sh`:

```bash
nano myscript.sh
```

Add the `date` command *before* the message. This way, the log will show the Time first, then the Action.

```bash
#!/bin/bash
date >> /home/labex/project/script.log
echo "The script is running" >> /home/labex/project/script.log
```

Save and Exit.

Run the script again:

```bash
./myscript.sh
```

Check the log:

```bash
cat script.log
```

Now you should see something like:

```plaintext
The script is running
Fri Oct 27 10:00:00 UTC 2023
The script is running
```

(The first line is from your previous test).

Now every action is stamped with a precise time. This is how you prove to your boss that the automated backup really did run at 3 AM!

In larger systems, logs also help answer harder questions such as whether a script ran twice, whether it stopped halfway, or how long it took between runs. Good logs turn invisible automation into something you can inspect.

*This step is checked by the lab.*

## 4. Verify Log History

Let's test the "Append" theory. If we used `>` (overwrite) instead of `>>` (append), our log file would never grow; it would just effectively show the last run.

This distinction matters whenever a script runs repeatedly. Overwriting is useful for status snapshots, but appending is usually better for historical records because it preserves the sequence of events.

Let's simulate a busy day where the script runs multiple times.

Run it three times in a row:

```bash
./myscript.sh
./myscript.sh
./myscript.sh
```

Now, read the diary:

```bash
cat script.log
```

You should see a growing list of entries, each with its own timestamp. This history is invaluable when troubleshooting. If a server crashed yesterday, you can scroll back in the log to yesterday's timestamp and see exactly what the script was doing at that moment.

*This step is checked by the lab.*

## 5. Summary

You have successfully taught your script to keep a diary.

In this lab, you learned:

1. **Redirection (`>>`)**: Sending "speech" to a file so it isn't lost.
2. **Appending**: Adding to the history instead of erasing it.
3. **Timestamping**: Adding the `date` so you know *when* things happened.

This is the standard way all professional services work in Linux. Whether it's a web server or a database, they all write to log files exactly like you just did.

