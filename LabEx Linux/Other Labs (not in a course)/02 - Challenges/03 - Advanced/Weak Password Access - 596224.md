# Weak Password Access

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | User Accounts, Terminal Sessions, Directory Navigation, File Viewing, Password Security, Authentication, Directory Listing |
| Lab page | [https://labex.io/labs/linux-weak-password-access-596224](https://labex.io/labs/linux-weak-password-access-596224) |

> In this challenge, you will act as a junior penetration tester to identify and exploit a weak password on a Linux system, gaining access to a user account and retrieving a hidden flag.

## Steps

1. Introduction
2. Weak Password Access Challenge (Advanced Version) *(checked)*
3. Weak Password Access Challenge (Beginner Version) *(checked)*
4. Summary

---

## 1. Introduction

You are a junior penetration tester at a cybersecurity firm. Your first assignment is to audit a client's internal server for common vulnerabilities.

Initial scans have revealed a non-standard user account named `visitor`. Your senior colleague suspects it might be a misconfigured guest account with a predictable, weak password.

Your mission is to confirm this suspicion. You must attempt to gain access to the `visitor` account, and if successful, find proof of access by locating a "flag" file left as a honeypot. This is a classic entry point for attackers, and learning to spot it is a fundamental skill for any security professional.

## 2. Weak Password Access Challenge (Advanced Version)

Gain access to the `visitor` account using a weak password and retrieve the flag file. This challenge is designed for advanced users who know their way around Linux user management and file systems, with no hints provided to test your expertise.

### Your Mission

**Access the visitor account and display the content of the hidden flag file on your terminal.**

If you're finding this challenge too difficult, don't worry! You can always skip to the next step for a beginner-friendly version with detailed guidance.

*This step is checked by the lab.*

## 3. Weak Password Access Challenge (Beginner Version)

> **Reminder:** If you have already completed Step 1, you can directly click "Continue" to proceed.

Your objective is to gain access to the `visitor` account by guessing its password and then find the flag file to prove you were successful.

#### Tasks

1. Switch from the current `labex` user to the `visitor` user.
2. Once logged in as `visitor`, navigate to the user's home directory.
3. Find and display the content of the `flag.txt` file located in a hidden secure directory.

#### Requirements

- You must use the `su` command to switch users.
- The target username is `visitor`.
- The password is a common, weak password often used for guest accounts.

#### Hints

- The command to switch to another user is `su <username>`.
- Common weak passwords often combine a simple word with numbers. Consider trying `password`.
- A user's home directory is typically located at `/home/<username>`. The `cd` command can be used to navigate there, or you can use `cd ~`.
- Use the `ls -la` command to list all files (including hidden ones) in a directory. Hidden directories start with a dot (.).
- Use the `cat` command to view a file's content.
- After finding the flag, you will need to return to the `labex` user's shell to submit the challenge. You can do this by typing `exit`.

*This step is checked by the lab.*

## 4. Summary

Congratulations on completing the challenge!

You have successfully demonstrated how a weak password can lead to a security breach. You practiced using the `su` command to switch user contexts and basic file system navigation to locate and read a sensitive file.

In the real world, exploiting weak passwords is one of the most common methods attackers use to gain initial access to a system. This exercise highlights the critical importance of enforcing strong password policies for all user accounts. As a security professional, knowing how to test for and identify this vulnerability is a fundamental and valuable skill in system hardening and penetration testing.

