# Dynamic Analysis with strace

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Output Redirection, File Viewing, Directory Listing, File Metadata, Command Execution, File Searching, Network Connection Inspection |
| Lab page | [https://labex.io/labs/linux-dynamic-analysis-with-strace-656204](https://labex.io/labs/linux-dynamic-analysis-with-strace-656204) |

> In this lab, you will observe malware behavior in action using dynamic analysis. Within an isolated environment, you will execute a simulated malicious binary and use strace to monitor its real-time interactions with the Linux kernel, tracking file modifications and network connections.

## Steps

1. Introduction
2. Set up Isolated Execution *(checked)*
3. Trace System Calls (strace) *(checked)*
4. Identify Malicious File Modifications *(checked)*
5. Identify Network Connections *(checked)*
6. Summary

---

## 1. Introduction

Dynamic analysis is a core technique in cybersecurity used to understand how a suspicious program behaves by executing it in a controlled environment. Instead of just reading the code (static analysis), you watch what the program actually does when it runs.

This gives you a different kind of truth than static analysis. Static analysis tells you what the file contains. Dynamic analysis tells you what the program actually attempts under a particular execution path. Mature investigations usually need both views, because some clues are visible only before execution and others only during execution.

In the Linux ecosystem, one of the most powerful tools for dynamic analysis is `strace`. Whenever a program wants to interact with the system—such as reading a file, deleting a file, or connecting to the internet—it must ask the Linux kernel for permission using a "system call". The `strace` utility intercepts and records these system calls, allowing you to see exactly what a program is trying to do behind the scenes.

In this lab, you will act as a security analyst. You have been provided with a simulated malware sample. Your goal is to safely execute this binary and use `strace` to uncover its hidden behaviors, specifically focusing on the files it modifies and the network connections it attempts to establish.

## 2. Set up Isolated Execution

In this step, you will prepare your environment and inspect the suspicious file you have been tasked to analyze.

Isolation is not just a safety slogan. It is part of experimental control. If you want to understand a sample's behavior, you need an environment where you can observe its actions without outside noise, while also preventing those actions from causing harm beyond the sandbox.

When analyzing malware, it is crucial to work within a strictly isolated environment (often called a sandbox) to prevent the malicious code from infecting your actual computer or spreading across your network. The LabEx virtual machine you are currently using serves as this safe, isolated environment.

Your default working directory is `~/project`. A simulated malware binary named `malware_sim` has already been placed in this directory for you.

First, let's list the contents of your current directory to confirm the file is present. Use the `ls` command with the `-l` flag to see detailed information about the file, including its permissions.

```bash
ls -l
```

You should see output similar to this, indicating that `malware_sim` is an executable file:

```plaintext
total 16
-rwxr-xr-x 1 labex labex 16384 Aug 10 10:00 malware_sim
```

Before running any unknown file, it is a good practice to determine its file type. In Linux, file extensions (like `.exe` or `.txt`) are not mandatory, so a file's true nature might be hidden. You can use the `file` command to inspect the file's headers and determine what kind of data it contains.

Run the following command to inspect the simulated malware and save the result to `file_type.txt`:

```bash
file malware_sim > file_type.txt
cat file_type.txt
```

The output will reveal that it is an ELF (Executable and Linkable Format) file, which is the standard format for executables in Linux:

```plaintext
malware_sim: ELF 64-bit LSB pie executable, x86-64, version 1 (SYSV)...
```

Now that we have confirmed the file is a Linux executable, we are ready to begin our dynamic analysis.

*This step is checked by the lab.*

## 3. Trace System Calls (strace)

In this step, you will use the `strace` command to execute the malware and capture its system calls.

`strace` works at the kernel boundary. That means it does not care what programming language the sample was written in or how messy the internal code is. If the program wants to open a file, create a socket, or remove a path, those requests eventually show up as system calls.

A system call is how a program requests a service from the Linux kernel. If a program wants to allocate memory, read a file, or send data over the network, it must use a system call. By monitoring these calls, we can understand exactly what the program is doing, regardless of how its internal code is written.

Let's run the malware using `strace`. We will use the `./` prefix to tell Linux to look for the executable in the current directory.

```bash
strace ./malware_sim
```

When you run this command, your terminal will be flooded with text. This is because even a simple program makes dozens of system calls just to start up and load necessary libraries before it even begins its main malicious tasks.

```plaintext
execve("./malware_sim", ["./malware_sim"], 0x7ffc... /* 23 vars */) = 0
brk(NULL)                               = 0x55b...
arch_prctl(0x3001 /* ARCH_??? */, 0x7ffe...) = -1 EINVAL (Invalid argument)
access("/etc/ld.so.preload", R_OK)      = -1 ENOENT (No such file or directory)
...
```

Because the output is so overwhelming, it is usually better to save the `strace` output to a file so you can analyze it carefully later. You can do this using the `-o` flag followed by the name of the file where you want to save the logs.

Run the command again, but this time save the output to a file named `trace.log`:

```bash
strace -o trace.log ./malware_sim
```

This time, the program will run silently, and all the system call data will be written to `trace.log`. You can verify the file was created by listing the directory contents again:

```bash
ls -l trace.log
```

*This step is checked by the lab.*

## 4. Identify Malicious File Modifications

In this step, you will filter the system calls to focus specifically on how the malware interacts with the file system.

This is an example of turning a noisy execution trace into a question-driven trace. Analysts rarely read every line equally. They narrow attention to behaviors that matter for the current hypothesis, such as persistence, file tampering, credential access, or network communication.

Malware often drops new files (like backdoors or ransom notes) or deletes existing files (like system logs or important documents). In Linux, creating or opening a file typically involves the `openat` system call, while deleting a file involves the `unlink` system call.

While you could search through the `trace.log` file you created earlier, `strace` provides a built-in way to filter system calls by category using the `-e` flag. To only see system calls related to file operations, you can use `-e trace=file`.

Run the following command to execute the malware again, but this time only display file-related system calls:

```bash
strace -e trace=file -o file_trace.log ./malware_sim
cat file_trace.log
```

Look closely at the output. Towards the end of the startup sequence, you will spot the malicious behavior:

```plaintext
...
openat(AT_FDCWD, "/tmp/malicious_drop.txt", O_WRONLY|O_CREAT|O_TRUNC, 0666) = 3
unlink("/tmp/dummy_target.txt")         = 0
+++ exited with 0 +++
```

Let's break down what we discovered. The `openat(..., "/tmp/malicious_drop.txt", O_WRONLY|O_CREAT...)` system call shows that the malware created a new file named `malicious_drop.txt` in the `/tmp` directory. The `O_CREAT` flag explicitly confirms it is creating the file. Furthermore, the `unlink("/tmp/dummy_target.txt")` system call indicates that the malware deleted a file named `dummy_target.txt` from the `/tmp` directory.

If you rerun the sample more than once, you may instead see `unlink("/tmp/dummy_target.txt") = -1 ENOENT`. This means the file had already been removed during a previous execution. The important clue is that the program still attempts the `unlink` call, which tells you deletion behavior is part of the sample's logic.

By filtering the `strace` output, you successfully identified the malware's file system payload without needing to read its source code.

*This step is checked by the lab.*

## 5. Identify Network Connections

In this step, you will analyze the malware to see if it attempts to communicate with the outside world.

Outbound communication is one of the highest-value malware behaviors to identify because it often reveals command-and-control infrastructure, staging servers, or exfiltration paths. Even a failed connection attempt can still produce actionable indicators for hunting and blocking.

Malware frequently connects to remote servers to download additional payloads, steal data, or receive commands from an attacker (known as Command and Control, or C2). In Linux, network communication starts with creating a `socket` and then using `connect` to establish a connection to a specific IP address and port.

Just as we filtered for file operations, we can tell `strace` to only show network-related system calls by using `-e trace=network`.

Run the following command to trace the malware's network activity:

```bash
strace -e trace=network -o network_trace.log ./malware_sim
cat network_trace.log
```

Examine the output carefully:

```plaintext
socket(AF_INET, SOCK_STREAM, IPPROTO_IP) = 3
connect(3, {sa_family=AF_INET, sin_port=htons(80), sin_addr=inet_addr("1.1.1.1")}, 16) = 0
+++ exited with 0 +++
```

Here is what the malware is doing. First, the `socket(AF_INET, SOCK_STREAM, ...)` system call shows that the malware creates a network socket, where `AF_INET` means it is using IPv4, and `SOCK_STREAM` means it is using TCP (Transmission Control Protocol). Next, the `connect(..., sin_port=htons(80), sin_addr=inet_addr("1.1.1.1")...)` call indicates that the malware attempts to connect to the IP address `1.1.1.1` on port `80`, which is the standard port for unencrypted HTTP web traffic.

Through dynamic analysis, you have now extracted a critical Indicator of Compromise (IoC): the IP address `1.1.1.1`. In a real-world scenario, you could use this IP address to block the malware on your firewall or search your network logs to see if any other computers have been infected.

*This step is checked by the lab.*

## 6. Summary

You have successfully completed the dynamic analysis lab.

In this lab, you learned how to safely observe the behavior of a suspicious binary using `strace`. You discovered how to capture all system calls to a log file and, more importantly, how to filter those calls to find exactly what you are looking for. By isolating file operations (`trace=file`) and network operations (`trace=network`), you were able to uncover the malware's hidden actions, including dropping a malicious file, deleting a target file, and attempting to connect to an external IP address. These skills are fundamental for any cybersecurity professional analyzing potential threats.

