# Memory Extraction

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Output Redirection, File Viewing, Command Execution, Security Controls, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-memory-extraction-656202](https://labex.io/labs/linux-memory-extraction-656202) |

> In this lab, you will learn that critical evidence often only exists in volatile RAM. You will practice capturing a live memory dump from a running Linux system using a dedicated acquisition tool.

## Steps

1. Introduction
2. Capture a Live Memory Dump *(checked)*
3. Verify Dump Integrity *(checked)*
4. Confirm the Dump Contains Readable Evidence *(checked)*
5. Summary

---

## 1. Introduction

In the field of digital forensics and incident response, volatile memory (RAM) is a goldmine of information. Critical evidence such as plaintext passwords, decrypted encryption keys, active network connections, and stealthy fileless malware often exists only in RAM and is permanently lost if the system is powered off.

This creates a constant tradeoff in incident response. Shutting a system down may contain an incident, but it can also destroy the most valuable evidence. That is why responders often distinguish between collection steps that preserve volatile state first and deeper containment steps that can happen afterward.

In this lab, you will learn how to perform a live memory extraction on a Linux system. You will use a dedicated acquisition tool named `avml` (Acquire Volatile Memory for Linux), which is designed to capture RAM into a file for later analysis. By the end of this lab, you will understand how to create a memory dump, verify its integrity, and confirm that it contains readable evidence.

## 2. Capture a Live Memory Dump

In digital forensics, a core principle is to preserve volatile evidence before the system is shut down. Active sessions, plaintext secrets, and malware artifacts may exist only in RAM, so responders often capture memory first and investigate second.

This order is specific to live response. With disk forensics, the evidence is comparatively stable. With memory forensics, delay itself is destructive because the operating system constantly reuses RAM. Even normal activity can overwrite the clues you are trying to preserve.

In this lab, the acquisition tool is named `avml`. Its job is simple: read the system's volatile memory and write the captured bytes into a file you can examine later.

First, ensure you are in your project directory:

```bash
cd ~/project
```

Now, run the acquisition tool and tell it to save the dump into a file named `ram.dump`.

```bash
avml ram.dump
```

You should see output similar to this:

```plaintext
Acquiring volatile memory...
Memory dump saved to ram.dump
```

*This step is checked by the lab.*

## 3. Verify Dump Integrity

In any forensic investigation, maintaining the chain of custody and proving the integrity of your evidence is mandatory. As soon as a memory dump is captured, you should generate a cryptographic hash of the file.

The same integrity principle you used for disk images applies here as well. Memory is more volatile to acquire, but once it has been written to a dump file, it should be handled like any other evidence artifact: hashed, documented, and preserved in a way that supports later verification.

We will use the SHA-256 algorithm to generate a hash for `ram.dump` and save it to a file named `ram.sha256`.

Run the following command:

```bash
sha256sum ~/project/ram.dump > ~/project/ram.sha256
```

Then inspect the hash file:

```bash
cat ~/project/ram.sha256
```

You will see a long alphanumeric string followed by the filename, similar to this:

```plaintext
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  /home/labex/project/ram.dump
```

*This step is checked by the lab.*

## 4. Confirm the Dump Contains Readable Evidence

A raw memory dump is mostly binary noise, but it often still contains readable strings such as usernames, environment variables, and session tokens. A quick `strings` search is a simple way to confirm that the dump really contains live memory content worth analyzing.

This is a sanity-check step, not a full analysis method. It helps answer an early practical question: did the capture succeed, and does the dump contain obvious human-readable artifacts? Later tools can give structure, but this first check is fast and informative.

Run the following command to extract readable strings that mention `labex` and save them into a new file named `ram_strings.txt`:

```bash
strings ~/project/ram.dump | grep "labex" > ~/project/ram_strings.txt
```

Then inspect the saved output:

```bash
cat ~/project/ram_strings.txt
```

You should see at least one readable line that contains the word `labex`, such as a session token or path fragment:

```plaintext
labex-session-token=memory-demo
```

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have successfully completed the Memory Extraction lab.

You have learned how volatile memory holds critical system information and practiced the standard forensic procedure for capturing it. By using a dedicated acquisition tool, you created a live RAM dump, secured its integrity with a SHA-256 hash, and confirmed that the dump contains readable evidence for later analysis.

