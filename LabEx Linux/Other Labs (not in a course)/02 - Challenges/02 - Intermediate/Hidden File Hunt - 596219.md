# Hidden File Hunt

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Listing, File Viewing, Directory Navigation, Filesystem Paths, Terminal Sessions, Security Objectives |
| Lab page | [https://labex.io/labs/linux-hidden-file-hunt-596219](https://labex.io/labs/linux-hidden-file-hunt-596219) |

> In this challenge, you'll act as a system administrator to find a secret flag hidden in a file that isn't visible with standard commands.

## Steps

1. Introduction
2. Introduction to CTF Challenges *(checked)*
3. Hidden File Hunt Challenge (Advanced Version) *(checked)*
4. Hidden File Hunt Challenge (Beginner Version) *(checked)*
5. Summary

---

## 1. Introduction

Welcome, System Administrator! You've just joined a top-secret project, and your first task is a simple but crucial security check. A previous admin left a 'flag' in a configuration file for verification purposes, but they hid it to prevent accidental discovery.

Your mission, should you choose to accept it, is to locate this hidden file within the `~/project/secrets` directory and retrieve the flag. This skill is fundamental for any sysadmin, as many important configuration files and logs are hidden by default to keep the system tidy and secure. Prove your skills and find the flag!

> **Notice:** This challenge is divided into three steps. Step 1 introduces CTF concepts, Step 2 is the advanced version with no hints for experienced users, and Step 3 is beginner-friendly with detailed guidance. Start with Step 1 to learn the basics!

## 2. Introduction to CTF Challenges

### What is CTF?

**Capture The Flag (CTF)** is a cybersecurity game where you solve puzzles and find hidden "flags" - secret pieces of information. Think of it as a digital treasure hunt!

![What is CTF?](../../../images/596219/what-is-ctf.png)

### About This Lab Series

This series is made for complete beginners - people with zero cybersecurity experience. The challenges are super basic and include step-by-step instructions. Don't worry if you're new to this - we all start somewhere!

### The Basics You Need to Know

#### The Flag

- A flag is usually a secret string like `labex{flag_content_here}`
- In this challenge, we're looking for: `labex-xxxx`
- Finding the flag proves you completed the challenge

#### Common Challenge Types

- **Web**: Finding website security issues
- **Forensics**: Analyzing files and evidence
- **Crypto**: Breaking codes and encryption
- **Linux/Misc**: General system challenges (like this one!)

#### Tools You'll Use

- **Terminal**: The command line interface
- **Basic commands**: Like ls, cat, grep
- **Network tools**: Like nmap, telnet, ssh

That's it for the basics! Ready to try your first challenge?

*This step is checked by the lab.*

## 3. Hidden File Hunt Challenge (Advanced Version)

Find the hidden flag file in the `~/project/secrets` directory and display its content. This challenge is designed for advanced users who know their way around Linux file systems, with no hints provided to test your expertise.

### Your Mission

**Show the content of the hidden flag file on your terminal.**

![Challenge screenshot showing file path](../../../images/596219/20250905-09-23-52-ADFBXFBM.png)

If you're finding this challenge too difficult, don't worry! You can always skip to the next step for a beginner-friendly version with detailed guidance.

*This step is checked by the lab.*

## 4. Hidden File Hunt Challenge (Beginner Version)

> **Reminder:** If you have already completed Step 2, you can directly click "Continue" to proceed.

Your mission is to find a hidden file in the `~/project/secrets` directory and read its content to find the flag. Standard listing commands won't be enough. You'll need to use your Linux knowledge to uncover what's hidden.

#### Tasks

1. Navigate to the `~/project/secrets` directory.
2. List all files, including hidden ones, to find the secret file.
3. Display the content of the hidden file to reveal the flag.

#### Requirements

- All operations must be performed in the terminal.
- You must first change your directory to `~/project/secrets`.
- You must use the `ls` command with the correct option to view hidden files.
- You must use the `cat` command to display the file's content.

#### Examples

An attempt to list files with the standard `ls` command will show nothing:

```bash
ls
```

```plaintext

```

Using some particular parameters, we can list all files, including hidden ones.

The final output after displaying the file's content should look like this, revealing the flag:

```plaintext
labex-hidden-treasure
```

#### Hints

- In Linux, files and directories that start with a dot (`.`) are hidden from normal view.
- Check the manual for the `ls` command (`man ls`) to find an option that lists 'all' entries.
- The option you are looking for is a single letter, often associated with the word 'all'.

*This step is checked by the lab.*

## 5. Summary

Congratulations on completing the challenge! You've successfully learned about CTF concepts and found a hidden file to retrieve the secret flag.

In this challenge, you have learned:

- **CTF Basics**: What Capture The Flag competitions are and their fundamental concepts
- **Flag Format**: How to recognize and work with CTF flags
- **Hidden Files**: How files are hidden in Linux (by starting their names with a `.`)
- **File Discovery**: How to use the `ls -a` command to list all files, including hidden ones
- **Content Reading**: How to use the `cat` command to display the contents of any text file

These skills form the foundation for cybersecurity challenges and Linux system administration. You've taken your first step into the exciting world of CTF competitions!

