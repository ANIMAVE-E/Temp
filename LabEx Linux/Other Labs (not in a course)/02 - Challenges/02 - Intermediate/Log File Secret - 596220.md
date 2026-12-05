# Log File Secret

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, Directory Listing, Text Pattern Searching, File Viewing, Command Pipelines |
| Lab page | [https://labex.io/labs/linux-log-file-secret-596220](https://labex.io/labs/linux-log-file-secret-596220) |

> In this challenge, you'll step into the shoes of a system administrator to find a secret flag hidden within system log files using common Linux command-line tools.

## Steps

1. Introduction
2. Log File Secret Challenge (Advanced Version) *(checked)*
3. Log File Secret Challenge (Beginner Version) *(checked)*
4. Summary

---

## 1. Introduction

Welcome, Junior System Administrator! You've just joined a fast-paced tech company, and as part of your onboarding, a senior engineer has left you a small challenge. A "secret flag" has been embedded within a log file on this server to test your command-line prowess.

Your mission, should you choose to accept it, is to locate this flag. This isn't just a game; it's a simulation of a critical real-world task. Every day, system administrators and developers dive into log files to diagnose problems, track down bugs, and monitor system health.

Successfully finding this flag will prove your readiness to handle real operational tasks. Mastering log file analysis is your key to understanding the secret language of servers. Let's get started and uncover the secret!

## 2. Log File Secret Challenge (Advanced Version)

Locate the secret flag hidden somewhere in the `/var/log` directory and display its content on your terminal. This challenge is designed for experienced users who know their way around Linux file systems and text search tools, with no hints provided to test your expertise.

### Your Mission

**Find and display the complete flag from the log files.**

If you're finding this challenge too difficult, don't worry! You can always skip to the next step for a beginner-friendly version with detailed guidance.

*This step is checked by the lab.*

## 3. Log File Secret Challenge (Beginner Version)

Your objective is to locate the secret flag hidden somewhere in the `/var/log` directory. You'll need to use your Linux command-line skills to search through the files and find the line containing the flag.

#### Tasks

1. Navigate to the `/var/log` directory.
2. Search for the line containing the string `FLAG`.
3. Identify the complete flag.

#### Requirements

- You must perform your search within the `/var/log` directory.
- You must use a command-line tool like `grep` to find the flag.
- The flag is in the format `FLAG{...}`.

#### Hints

- Start by changing your current directory to `/var/log` using the `cd` command.
- The `ls` command can help you see the files in the current directory.
- `grep` is a powerful tool for searching text. The `-r` option allows for a recursive search, which is useful if you don't know the exact filename. For example: `grep -r "some_text" .`
- You can also pipe the output of one command to another. For instance, `cat somefile.log | grep "some_text"`.

*This step is checked by the lab.*

## 4. Summary

Congratulations on finding the secret flag! In this challenge, you've practiced a fundamental skill for any Linux user: searching through log files.

You learned how to use the `cd` command to navigate the filesystem and, more importantly, how to use the powerful `grep` command to quickly find specific information within files. This skill is invaluable for debugging applications, monitoring system activity, and performing security audits.

Keep honing your command-line skills. They are the foundation of efficient system administration and development. Well done!

