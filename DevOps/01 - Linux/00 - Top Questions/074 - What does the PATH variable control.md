# What does the PATH variable control

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-does-the-path-variable-control

#### **Interviewer:**

What does the PATH variable control?

#### **Himanshu:**

It is the list of directories the shell searches when you type a command name without giving a full path.

#### **Interviewer:**

How does that search work and step by step?

#### **Himanshu:**

Type ls and the shell checks each directory listed in PATH and in order. Until it finds an executable file called ls.

That is exactly why command not found usually means PATH is missing the directory that contains the tool you are trying to run.

#### **Interviewer:**

Does the order of directories in PATH matter. If the same command name exists in more than one of them?

#### **Himanshu:**

Yes. It matters a lot.

Whichever directory comes first in PATH wins.

The shell stops looking the moment it finds the first match and it does not keep searching for a better one further down the list.

That is a common source of confusion when someone has two different versions of the same tool installed in different locations.

#### **Interviewer:**

How would you add a new directory to PATH permanently for your user?

#### **Himanshu:**

Add an export line to your shell profile file and something like export PATH equals dollar PATH colon slash new directory.

Order matters there too.

Appending to the end versus prepending to the front changes which version of a tool gets found first. If there is a naming conflict.

#### **Interviewer:**

What is the security risk of having a relative path and like a dot for the current directory and included in PATH?

#### **Himanshu:**

That is a real risk and most systems deliberately avoid it by default.

If the current directory is in PATH and running a command in an untrusted directory could accidentally execute a malicious file with the same name as a normal command and placed there by someone else.

That is exactly why including the current directory in PATH is generally considered bad practice and it is not included by default on any reasonably configured system.
