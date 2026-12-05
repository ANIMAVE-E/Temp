# Accessing Your Linux Environment

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal Sessions, User Identity, Elevated Privileges, Filesystem Paths, System Identification |
| Lab page | [https://labex.io/labs/accessing-your-linux-environment-635939](https://labex.io/labs/accessing-your-linux-environment-635939) |

> In this lab, you will learn how to access a Linux environment and verify basic system information using terminal commands. You will master fundamental skills to identify your user identity and system details.

## Steps

1. Introduction
2. Understand the Terminal *(checked)*
3. Distinguish User Prompts *(checked)*
4. Check Current Location *(checked)*
5. Check System Hostname *(checked)*
6. Summary

---

## 1. Introduction

Welcome to the world of Linux! In this lab, you will take your first steps into the Linux environment. Unlike graphical user interfaces (GUIs) found on Windows or macOS desktops, Linux servers are often managed through a Command Line Interface (CLI), also known as the **Terminal**.

The terminal allows you to interact with the computer by typing text commands. It is a powerful tool that gives you direct control over the system.

For a beginner, the terminal can feel unfamiliar because there are no buttons to click and no windows to drag around. That is normal. In Linux operations work, the terminal is important not because it looks old, but because it is precise, fast, and works well even on remote servers with no desktop environment.

A small piece of background helps here. Linux itself began in 1991 as a kernel project started by Linus Torvalds. Over time, it grew into the operating system family that now powers huge parts of the internet, cloud platforms, embedded devices, and servers. One reason Linux became so influential is that text-based administration works reliably across many different machines and network conditions.

Your first goal in this course is not to memorize many commands. It is to build a mental model: when you open a terminal, you are starting a text conversation with the operating system. You type a request, the system runs it, and then it shows the result.

In this lab, you will learn how to:

1. Interact with the system terminal.
2. Distinguish between a standard user and the root (administrator) user.
3. Verify your current identity using the `whoami` command.
4. Check the system's name using the `hostname` command.

## 2. Understand the Terminal

Imagine the difference between a restaurant menu and talking to a chef. A graphical interface (GUI) is like a picture menu: easy to use but limited to what's shown. The terminal is like talking directly to the chef: you can ask for exactly what you want, even if it's not on the menu.

The **Terminal** is your direct line to the computer. It may look like a simple black screen with text, but it is a superpower that gives you complete control over the system.

There is also a small distinction worth knowing early:

- The **terminal** is the text window you interact with.
- The **shell** is the program inside that window that reads your commands and asks Linux to run them.

You do not need to master the shell yet. Just remember that something is listening to what you type and turning it into action.

There is a bit of history behind the word **terminal**. Long before modern laptops, people often interacted with large shared computers through physical text devices called terminals. They were essentially keyboards and screens connected to another machine. Modern terminal windows imitate that old style of interaction, which is why command-line culture still uses the same vocabulary.

### Your First Conversation

In the LabEx environment, the terminal is already open for you.

![Terminal](../../../images/635939/20251216-10-34-58-no9b34bP@2x.png)

The blinking cursor indicates that the computer is waiting for your input. It is essentially asking, **"What should I do next?"**

Let's start with a fundamental question: **"Who am I?"**

In Linux, we use specific commands to communicate. To ask "Who am I?", use the command `whoami`.

Click on the terminal window to ensure it is active. Type `whoami` and press **Enter**.

```bash
whoami
```

![whoami command output](../../../images/635939/20251217-08-29-41-ICAXyt0e.png)

You should see an output similar to this:

```plaintext
labex
```

**Congratulations!** You have successfully communicated with the computer. It replied that your current username is `labex`.

This may seem like a tiny result, but it establishes an important Linux habit: before doing anything else, confirm who you are and what environment you are working in.

That habit matters because Linux and Unix were designed as multi-user systems. From the beginning, these systems expected different people to log in, work, and have different permissions on the same machine.

*This step is checked by the lab.*

## 3. Distinguish User Prompts

In Linux, the command prompt (the text before the cursor) provides valuable information about your current status. In the LabEx environment, knowing how to read this prompt is essential.

Beginners often focus only on the command they want to type next. Experienced operators also read the prompt first. That quick glance helps answer questions like "Am I a normal user or administrator?" and "Am I in the directory I think I am in?"

For standard users, the prompt looks like `labex:project/ $`.

- `labex`: Your current username.
- `project/`: Your current directory location (short for `/home/labex/project`).
- `$`: The symbol indicating a **standard user**.

For the root user (administrator), the prompt changes to `root@hostname:~#`.

You do not need to understand every symbol yet. For now, treat the prompt as a status bar that gives you context before every command.

### The Dollar Sign ($) vs Hash Sign (#)

- **$ (Dollar Sign)**: Indicates a **standard user**. This is the default and safest mode, preventing accidental system damage.
- **# (Hash Sign)**: Indicates the **root user** (superuser). The root user has full administrative control.

The idea of a powerful administrator account comes from Unix tradition. Linux inherited that model. The name **root** is special because it refers to the account with authority over the whole system. That is convenient for maintenance, but dangerous if used carelessly, because a root command can affect nearly any file or setting.

Let's observe this difference in practice.

First, look at your current prompt. It should end with a `$`.

```plaintext
labex:project/ $
```

Now, switch to the root user temporarily using the `sudo` command. `sudo` stands for "SuperUser DO" and allows you to execute commands with administrative privileges.

In many modern Linux systems, administrators are encouraged to use `sudo` instead of logging in as root all the time. This keeps normal work separated from administrative work and makes elevated actions more deliberate.

```bash
sudo -i
```

Observe the prompt change. It now ends with a `#`.

```plaintext
root@<hostname>:~#
```

**Note**: The hostname part will be a random string of characters in your environment.

It is best practice to work as a standard user unless you specifically need administrative powers. Type `exit` to return to your standard user.

```bash
exit
```

You should see the `$` prompt again.

This distinction matters because Linux follows the principle of least privilege: use only the amount of power you need. Working as a standard user by default reduces the chance of accidental damage.

*This step is checked by the lab.*

## 4. Check Current Location

In Step 1, you asked "Who am I?". Now, let's ask the system: **"Where am I?"**

To find your exact location in the file system, use the command `pwd`, which stands for **P**rint **W**orking **D**irectory.

The phrase **working directory** simply means "the folder your shell is currently standing in." Many Linux commands behave differently depending on where you are, so your identity and your location are the two pieces of context you should learn to check early and often.

The word **path** is also important. A path is the written address of a location in the filesystem. Linux uses the forward slash `/` to separate each level in that address. You will see this pattern everywhere, from directories to configuration files to log locations.

Type the following command in your terminal:

```bash
pwd
```

You will see output showing your current path:

```plaintext
/home/labex/project
```

This confirms you are inside the `project` folder, which is located in the `labex` home directory.

Don't worry if the path looks complex right now. For now, simply understand that `pwd` tells you your location within the system.

*This step is checked by the lab.*

## 5. Check System Hostname

Just as every user has a name, every computer on a network has a **hostname**. This helps identify the machine, which is especially important when checking which server you are currently logged into.

This is another real-world safety habit. In operations work, engineers often connect to many machines that look similar. Running the right command on the wrong host can cause confusion or outages, so checking the hostname is simple but important.

A hostname is the human-usable name of a machine inside a system or network. It may be something friendly like `web-01` or something automatically generated. Later in your Linux journey, you will see hostnames appear in prompts, logs, SSH sessions, and monitoring dashboards.

In this step, you will find out the name of your Linux environment.

Type the following command:

```bash
hostname
```

The output will display the system's hostname. In this environment, it is often a unique identifier similar to:

```plaintext
642890a1b2c3
```

Knowing the hostname is essential when managing multiple servers to ensure you are executing commands on the correct machine.

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed your first steps in the Linux environment.

In this lab, you have learned:

- **Terminal Access**: How to interact with the command line interface.
- **Prompts**: Understanding the difference between the standard user prompt (`$`) and the root user prompt (`#`).
- **Identity**: Using `whoami` to verify your username.
- **Location**: Using `pwd` to check your current directory.
- **System Info**: Using `hostname` to identify the machine.

These basic commands are the foundation for all future Linux operations. As you progress, you will learn how to manipulate files, install software, and manage system processes using this powerful interface.

