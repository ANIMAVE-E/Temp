# First Server Exploration

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, Filesystem Paths, User Identity, System Identification, Command Help |
| Lab page | [https://labex.io/labs/linux-first-server-exploration-636304](https://labex.io/labs/linux-first-server-exploration-636304) |

> In this challenge, you assume the role of a new system administrator. You must identify your user account, verify the server hostname, and navigate the file system using absolute and relative paths without a GUI.

## Steps

1. Introduction
2. Identity Verification *(checked)*
3. Check Hostname *(checked)*
4. Absolute Navigation *(checked)*
5. Relative Navigation *(checked)*
6. Read the Manual *(checked)*
7. Summary

---

## 1. Introduction

Welcome to your first day as a Junior System Administrator at LabEx Corp. You have been granted access to `labex-node-01`, one of our development servers.

However, the graphical interface is offline. You only have access to the raw terminal. This is a common real-world scenario.

Your mission is to orient yourself in this environment:

1. **Verify your identity** to ensure you have the correct permissions.
2. **Confirm the server's hostname** to ensure you are on the right machine.
3. **Navigate the file system** using both **absolute** and **relative** paths.
4. **Find help documentation** independently.

The Engineering Lead is watching your session logs. Good luck.

## 2. Identity Verification

Your first task is to confirm the user identity you are currently logged in as. In a multi-user environment, knowing your active identity is crucial for understanding your permissions and ensuring audit trails are accurate.

### Tasks

- Run the command that prints the name of the current user.
- Confirm that the terminal shows the username `labex`.

### Requirements

- Run the command that prints the effective username.
- The command output must be exactly `labex`.

### Examples

After running the correct command, the terminal should print:

```plaintext
labex
```

### Hints

<details>
<summary>Hint: Command Name</summary>

Think about the short command learners use to answer the question "Which account am I using right now?"

</details>

*This step is checked by the lab.*

## 3. Check Hostname

Now that you know *who* you are, you must confirm *where* you are. In a cluster of servers, verifying the hostname is critical to prevent running commands on the wrong machine.

### Tasks

- Run the command that prints the system hostname.
- Confirm that the terminal shows a machine identifier instead of a file path or username.

### Requirements

- Run the command that prints the system hostname.
- The command output must be the hostname of the current machine.

### Examples

After running the correct command, the terminal should print a hostname value such as:

```plaintext
ip-10-0-0-5
```

### Hints

<details>
<summary>Hint: Command Name</summary>

Use the standard command whose job is to display the system host name.

</details>

*This step is checked by the lab.*

## 4. Absolute Navigation

Your manager wants you to inspect the system configuration directory. This directory, `/etc`, is located at the root level of the file system. To ensure precision, you are required to navigate there using an **absolute path**.

Recall that an **absolute path** always starts with the root directory `/`, specifying the complete location regardless of where you currently are.

### Tasks

1. **Navigate**: Change directory to the system configuration directory `/etc`.
2. **Use Absolute Path**: Your command must start with `/`.

### Requirements

- Use `cd` to change into `/etc`.
- The path in your command must start with `/`.

### Examples

To move to the directory `/tmp`:

```bash
cd /tmp
```

### Hints

<details>
<summary>Hint: Absolute Paths</summary>

Start from the root directory, not from your current location. The target for this step is the system configuration directory.

</details>

*This step is checked by the lab.*

## 5. Relative Navigation

You have finished your inspection of `/etc`. It is time to return to the user's home directory. However, the Engineering Lead wants to test your understanding of **relative navigation**.

A **relative path** describes the location of a directory relative to your *current* position. You are currently in `/etc`. To get to `/home/labex`, you need to move "up" to the root and then "down" into `home/labex`.

### Tasks

1. **Navigate Home**: Move from `/etc` to `/home/labex`.
2. **Use Relative Path**: Use the parent directory symbol to move out of the current folder. Do NOT use a path starting with `/`.

### Requirements

- Start from `/etc` and use `cd` to reach `/home/labex`.
- Your command must use `..` and must not start the path with `/`.

### Examples

If you are in `/var/log` and want to go to `/var`:

```bash
cd ..
```

### Hints

<details>
<summary>Hint: The Parent Directory</summary>

Use the parent directory marker to move upward first, then continue into `home` and `labex` without starting the path with `/`.

</details>

*This step is checked by the lab.*

## 6. Read the Manual

Excellent work navigating. For your final task, prove you can find information independently.

You need to check the manual for the `pwd` command.

### Tasks

1. **Open Manual**: Access the manual page for the `pwd` command.
2. **Read & Exit**: View the description, then exit the viewer by pressing `q`.

### Requirements

- Run `man` for the `pwd` command.
- Open the `pwd` manual page and then return to the shell prompt by exiting the pager.

### Examples

To view the manual for `ls`:

```bash
man ls
```

### Hints

<details>
<summary>Hint: Manual Pages</summary>

Use the built-in manual system and target the command named in the task.

</details>

*This step is checked by the lab.*

## 7. Summary

Congratulations! You have successfully completed your first exploration of the server.

In this challenge, you demonstrated the core orientation skills required of every system administrator:

1. **Identity Verification**: Using `whoami` to ensure accountability.
2. **Host Verification**: Using `hostname` to ensure safety.
3. **Absolute Navigation**: Using `cd /path` for precision.
4. **Relative Navigation**: Using `cd ..` and `cd path` for speed and efficiency.
5. **Documentation**: Using `man` to find answers independently.

You are now ready to handle more complex file operations and system management tasks.

