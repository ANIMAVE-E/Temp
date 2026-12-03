# What is the umask and how does it affect new files

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-umask-and-how-does-it-affect-new-files

#### **Interviewer:**

What does umask do?

#### **Himanshu:**

It is a mask that subtracts permissions from the default when a new file is created.

It does not set permissions directly by itself.

It just blocks certain permission bits from being granted in the first place.

#### **Interviewer:**

What is a typical default umask value?

#### **Himanshu:**

022 is common.

Files start at a theoretical default of 666 and directories start at 777.

Subtract 022 from those and you land on 644 for new files and 755 for new directories.

Group and others lose write access as a result of that subtraction.

#### **Interviewer:**

Where would you go to change the umask?

#### **Himanshu:**

Usually in a shell profile file. So it applies to every new shell session for that user.

You can also set it explicitly inside a script and right before creating a sensitive file. If the system default is too permissive for that particular case.

Setting it in a script is safer when you cannot rely on the calling environment already having the right umask configured.

#### **Interviewer:**

Why would a team want to change the default umask at all?

#### **Himanshu:**

Shared servers are the usual reason.

If multiple people are working in the same directories and a tighter umask and like 027 instead of 022 and keeps new files from being readable by everyone by default.

That is a small change that can meaningfully reduce accidental exposure of files that were never meant to be shared that broadly.
