# Git Setup and Configuration

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Git Configuration, Command Execution |
| Lab page | [https://labex.io/labs/git-setup-and-configuration-636511](https://labex.io/labs/git-setup-and-configuration-636511) |

> In this lab, you will learn how to install Git and configure your global user identity, which is essential for tracking commits in version control.

## Steps

1. Introduction
2. Check Git Installation *(checked)*
3. Configure Your Name *(checked)*
4. Configure Your Email *(checked)*
5. Verify Configuration *(checked)*
6. Summary

---

## 1. Introduction

Welcome to the world of Version Control!

Imagine you are writing a very important book. Every time you finish a chapter or make a major change, you want to save a snapshot of your work. If you make a mistake later, you can easily go back to that snapshot.

**Git** is the tool that does this for code. It is a distributed version control system, which means every repository contains its own history instead of depending entirely on a central server.

That distributed design is one of Git's defining ideas. Even when you later use services such as GitHub or GitLab, the repository on your machine still has its own local history and can make commits independently.

Before you can start saving snapshots, which Git calls **commits**, you need to introduce yourself to Git. Every commit records an author identity so teams can see who made each change.

In this lab, you will:

1. Verify that Git is ready to use.
2. Set up your digital identity (Name and Email).
3. Confirm your settings.

## 2. Check Git Installation

First, we need to make sure the "Time Machine" software is actually installed on your computer.

Most Linux systems come with Git pre-installed. You can check this by asking Git for its version number.

This first check matters because Git is a command-line tool you will use constantly. Knowing it is installed and available removes one whole class of later troubleshooting problems.

Run the following command:

```bash
git --version
```

You should see output similar to this:

```plaintext
git version 2.34.1
```

If you see a version number, you are good to go!

*This step is checked by the lab.*

## 3. Configure Your Name

Now you need to introduce yourself.

When you save work in Git, it attaches a "badge" to that work. The first part of that badge is your **Name**.

We use the `git config` command to tell Git who you are. We use the `--global` flag so that this setting applies to *every* project on this computer (so you don't have to introduce yourself every time you start a new project).

That `--global` scope is important. Git configuration can exist at several levels, but global settings are a convenient default identity for all repositories owned by this user account.

Run this command (you can use your own name if you like):

```bash
git config --global user.name "LabEx User"
```

If the command is successful, it will be silent. Imagine Git nodding and writing your name in its notebook.

*This step is checked by the lab.*

## 4. Configure Your Email

The second part of your "badge" is your **Email Address**.

This is crucial because services like GitHub use your email to link your code to your online profile.

More fundamentally, Git stores author identity inside commit metadata. A commit is not just file content; it also records who created that snapshot and when.

Run the following command to set your email:

```bash
git config --global user.email "labex@example.com"
```

Again, Git will silently accept this information.

*This step is checked by the lab.*

## 5. Verify Configuration

Trust, but verify. Let's make sure Git recorded your details correctly.

You can ask Git to list all the settings it knows about.

Run this command:

```bash
git config --list
```

You should see a list of settings. Look for the ones we just added:

```plaintext
user.name=LabEx User
user.email=labex@example.com
```

If you see these lines, your Identity Card is ready!

Being able to inspect configuration is a useful habit. Git often behaves differently because of config values, so `git config --list` is one of the first places to look when something feels surprising.

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully set up your Git environment.

In this lab, you learned:

1. **Checking Version**: `git --version` confirms Git is installed.
2. **Setting Name**: `git config --global user.name "..."` sets your display name.
3. **Setting Email**: `git config --global user.email "..."` sets your contact info.
4. **Verifying**: `git config --list` shows your current settings.

Your "Time Machine" is now configured and knows who is operating it. You are ready to start your first project!

