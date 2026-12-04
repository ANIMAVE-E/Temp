# Linux Pattern-Based Killing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Signals, Process Inspection, Detached Command Execution, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-linux-pattern-based-killing-271359](https://labex.io/labs/linux-linux-pattern-based-killing-271359) |

> In this lab, you will learn how to effectively terminate Linux processes using pattern matching. Explore process management, basic termination techniques, and advanced options for selective process killing within Docker environments.

## Steps

1. Introduction
2. Understanding Process Management and Basic Process Termination *(checked)*
3. Selective Process Termination with Pattern Matching *(checked)*
4. Advanced Process Termination Options *(checked)*
5. Summary

---

## 1. Introduction

In Linux systems, effectively managing processes is crucial for maintaining system stability and performance. While the `kill` command allows process termination using a specific Process ID (PID), there are situations where you need to terminate multiple processes based on patterns. This is where the `pkill` command becomes invaluable.

This lab focuses on using the `pkill` command to terminate processes based on their names, arguments, or other criteria. You will learn how to identify running processes, terminate them selectively using pattern matching, and verify the results of your operations. These skills are essential for system administration and troubleshooting in Linux environments.

## 2. Understanding Process Management and Basic Process Termination

In this step, we'll explore how to identify running processes and terminate them using basic pattern matching. Linux provides several commands for process management, including `ps`, `pgrep`, and `pkill`.

### Creating Test Processes

Let's start by creating a simple script that we can run as a background process. We'll create multiple instances of this script to simulate a scenario where you need to terminate several similar processes.

First, navigate to the project directory and create a script called `rogue_app.sh`:

```bash
cd ~/project
nano rogue_app.sh
```

Add the following content to the script:

```bash
#!/bin/bash
while true; do
  echo "Process running with PID $$"
  sleep 5
done
```

This script runs an infinite loop, printing its Process ID (PID) every 5 seconds.

Now, make the script executable:

```bash
chmod +x ~/project/rogue_app.sh
```

Let's run multiple instances of this script in the background:

```bash
for i in {1..5}; do
  ~/project/rogue_app.sh &
done
```

The `&` at the end of the command runs each script instance in the background, allowing you to continue using the terminal.

### Viewing Running Processes

To see the processes you've just started, use the `ps` command with appropriate flags:

```bash
ps aux | grep rogue_app.sh
```

The output will look similar to this:

```
labex     12345  0.0  0.0   2308   580 pts/0    S    10:00   0:00 /bin/bash /home/labex/project/rogue_app.sh
labex     12346  0.0  0.0   2308   580 pts/0    S    10:00   0:00 /bin/bash /home/labex/project/rogue_app.sh
labex     12347  0.0  0.0   2308   580 pts/0    S    10:00   0:00 /bin/bash /home/labex/project/rogue_app.sh
labex     12348  0.0  0.0   2308   580 pts/0    S    10:00   0:00 /bin/bash /home/labex/project/rogue_app.sh
labex     12349  0.0  0.0   2308   580 pts/0    S    10:00   0:00 /bin/bash /home/labex/project/rogue_app.sh
labex     12350  0.0  0.0   2432   584 pts/0    S+   10:00   0:00 grep --color=auto rogue_app.sh
```

Note that the actual PIDs (the numbers in the second column) will be different on your system.

### Terminating Processes with pkill

Now, let's use the `pkill` command to terminate all instances of our script:

```bash
pkill -f rogue_app.sh
```

The `-f` option tells `pkill` to match against the full command line, not just the process name. This is important because when a script runs, the process name is often the interpreter (like `/bin/bash`) rather than the script name.

Verify that all instances of the script have been terminated:

```bash
ps aux | grep rogue_app.sh
```

You should now only see the `grep` command itself in the output:

```
labex     12351  0.0  0.0   2432   584 pts/0    S+   10:01   0:00 grep --color=auto rogue_app.sh
```

This confirms that all instances of `rogue_app.sh` have been successfully terminated.

*This step is checked by the lab.*

## 3. Selective Process Termination with Pattern Matching

In this step, you will practice selective process termination. In real-world scenarios, you often need to be more selective about which processes to terminate. The `pkill` command allows you to use pattern matching to target specific processes based on various criteria.

### Creating Processes with Different Arguments

Let's create a new script that we'll run with different command-line arguments:

```bash
cd ~/project
nano service_worker.sh
```

Add the following content to the script:

```bash
#!/bin/bash
while true; do
  echo "Running service worker with argument: $1"
  sleep 5
done
```

Make the script executable:

```bash
chmod +x ~/project/service_worker.sh
```

Now, let's run multiple instances of this script with different arguments:

```bash
~/project/service_worker.sh normal &
~/project/service_worker.sh normal &
~/project/service_worker.sh --malfunctioning &
~/project/service_worker.sh --malfunctioning &
~/project/service_worker.sh emergency &
```

This creates five background processes: two "normal" workers, two "malfunctioning" workers, and one "emergency" worker.

### Viewing Processes with Different Arguments

Check the running processes:

```bash
ps aux | grep service_worker.sh
```

You should see output similar to:

```
labex     12360  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh normal
labex     12361  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh normal
labex     12362  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh --malfunctioning
labex     12363  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh --malfunctioning
labex     12364  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh emergency
labex     12365  0.0  0.0   2432   584 pts/0    S+   10:05   0:00 grep --color=auto service_worker.sh
```

### Selective Termination with Pattern Matching

Now, let's selectively terminate only the processes with the `--malfunctioning` argument:

```bash
pkill -f "service_worker.sh --malfunctioning"
```

The `-f` option ensures that `pkill` matches against the full command line, including the arguments.

Verify that only the targeted processes have been terminated:

```bash
ps aux | grep service_worker.sh
```

You should now see only the "normal" and "emergency" processes:

```
labex     12360  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh normal
labex     12361  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh normal
labex     12364  0.0  0.0   2308   580 pts/0    S    10:05   0:00 /bin/bash /home/labex/project/service_worker.sh emergency
labex     12366  0.0  0.0   2432   584 pts/0    S+   10:06   0:00 grep --color=auto service_worker.sh
```

This demonstrates how you can selectively terminate processes based on specific patterns in their command lines.

Let's now terminate all remaining service worker processes:

```bash
pkill -f service_worker.sh
```

Verify that all service worker processes have been terminated:

```bash
ps aux | grep service_worker.sh
```

You should now only see the `grep` command itself:

```
labex     12367  0.0  0.0   2432   584 pts/0    S+   10:07   0:00 grep --color=auto service_worker.sh
```

*This step is checked by the lab.*

## 4. Advanced Process Termination Options

In this step, we'll explore some advanced options of the `pkill` command that allow for more sophisticated process management.

### Using Different Signal Types

By default, `pkill` sends the SIGTERM signal (signal 15) to processes. This signal allows processes to terminate gracefully, closing files and performing cleanup operations. However, there are cases where you might want to use a different signal.

Let's create a script that handles signals:

```bash
cd ~/project
nano signal_handler.sh
```

Add the following content to the script:

```bash
#!/bin/bash
trap 'echo "Received SIGHUP (1)"; exit 0' SIGHUP
trap 'echo "Received SIGINT (2)"; exit 0' SIGINT
trap 'echo "Received SIGTERM (15)"; exit 0' SIGTERM

echo "Process started with PID $$"
echo "Use: pkill -[signal] -f signal_handler.sh to send signals"
while true; do
  sleep 1
done
```

Make the script executable:

```bash
chmod +x ~/project/signal_handler.sh
```

Run the script in the background:

```bash
~/project/signal_handler.sh &
```

Now, let's try sending different signals to the process:

Send a SIGHUP signal (signal 1):

```bash
pkill -HUP -f signal_handler.sh
```

Start the script again and send SIGINT (signal 2):

```bash
~/project/signal_handler.sh &
pkill -INT -f signal_handler.sh
```

Start the script again and send the default SIGTERM (signal 15):

```bash
~/project/signal_handler.sh &
pkill -f signal_handler.sh # Default is SIGTERM
```

For each signal, you should see the corresponding message in the terminal output before the process exits.

### Terminating Processes by Age

`pkill` allows you to target a process based on its start time using the `--newest` option, which selects only the most recently started matching process. This option does not accept a count.

Let's create a few processes with different start times:

```bash
cd ~/project
nano age_test.sh
```

Add the following content to the script:

```bash
#!/bin/bash
while true; do
  echo "Process running with PID $$"
  sleep 5
done
```

Make the script executable:

```bash
chmod +x ~/project/age_test.sh
```

Start the first process:

```bash
~/project/age_test.sh &
```

Wait a few seconds, then start two more processes with a delay between them so each has a distinct start time:

```bash
sleep 5
~/project/age_test.sh &
sleep 1
~/project/age_test.sh &
```

Now, let's terminate only the most recently started process using the `--newest` option:

```bash
pkill -f --newest age_test.sh
```

Verify which processes are still running:

```bash
ps aux | grep age_test.sh
```

You should see the first two processes still running, along with the `grep` command itself. Only the third process, which started most recently, has been terminated.

Terminate the remaining two processes:

```bash
pkill -f age_test.sh
```

### Limiting pkill with Process Owner

You can also limit the actions of `pkill` to processes owned by a specific user. In a multi-user system, this is particularly useful.

For demonstration purposes, let's run a few processes as the current user:

```bash
~/project/rogue_app.sh &
~/project/rogue_app.sh &
```

Now, let's terminate these processes, but only those owned by your current user:

```bash
pkill -f -u $(whoami) rogue_app.sh
```

The `-u` option specifies the username of the process owner. The `$(whoami)` command substitution gets your current username.

Verify that all processes have been terminated:

```bash
ps aux | grep rogue_app.sh
```

You should only see the `grep` command itself in the output.

This ability to target processes by owner is particularly useful in multi-user environments where you want to avoid affecting processes belonging to other users.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have learned how to use the `pkill` command to manage processes in a Linux environment. This powerful command allows you to terminate processes based on various criteria, making it an essential tool for system administration.

Key concepts covered:

1. **Basic Process Termination**: You learned how to identify running processes using the `ps` command and terminate them using `pkill` with basic pattern matching.

2. **Selective Process Termination**: You explored how to use pattern matching to selectively target processes based on their command-line arguments, allowing for precise control over which processes to terminate.

3. **Advanced Process Termination Options**: You discovered advanced options of `pkill`, including how to:
   - Send different signal types to processes
   - Terminate processes based on their age
   - Limit the scope of `pkill` to processes owned by a specific user

These skills are valuable for maintaining system stability, managing resources, and troubleshooting in Linux environments. By mastering the `pkill` command, you have added an important tool to your Linux system administration toolkit.

