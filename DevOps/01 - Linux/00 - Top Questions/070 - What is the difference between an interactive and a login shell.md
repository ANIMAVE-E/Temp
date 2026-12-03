# What is the difference between an interactive and a login shell

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-an-interactive-and-a-login-shell

#### **Interviewer:**

What is the difference between an interactive shell and a login shell?

#### **Himanshu:**

A login shell is what you get when you log in and over SSH or at a physical console.

It reads a specific set of startup files and meant to run once per session.

#### **Interviewer:**

And an interactive shell?

#### **Himanshu:**

An interactive shell is one you open inside an already running session and like opening a new terminal tab.

It reads a different set of startup files and ones meant to apply to every new shell you open and not just the very first one.

#### **Interviewer:**

Why does that split matter in practice?

#### **Himanshu:**

It is exactly why bashrc and bash_profile end up handling different responsibilities.

Something set only in bash_profile will not automatically show up in a plain new terminal tab that is not itself a login shell.

That mismatch confuses a lot of people the first time they hit it.

#### **Interviewer:**

How would you check whether a given shell session is a login shell or not?

#### **Himanshu:**

Echo $0 sometimes shows a leading dash for a login shell. Though that is not fully reliable across every shell.

Shopt -q login_shell and in bash specifically and is a more dependable way to check.

#### **Interviewer:**

Can a shell be both non interactive and non login at the same time? What would that look like?

#### **Himanshu:**

Yes. That describes a script being run directly and like bash myscript.sh.

It is not interactive. Since there is no user typing commands and it is not a login shell either. Since no login process ever happened.

That combination reads essentially none of the usual startup files at all. This is exactly why scripts often need to explicitly set up their own environment rather than relying on anything from bashrc or profile files.
