# What does the chmod command do

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-does-the-chmod-command-do

#### **Interviewer:**

What does chmod do?

#### **Himanshu:**

It changes permissions on a file.

- Read
- Write
- Execute

Those three permissions can be set separately for the owner and the group and everyone else.

#### **Interviewer:**

Can you give a practical example?

#### **Himanshu:**

Sure.

Chmod 755 script.sh means the owner gets read and write and execute.

Group and others get read and execute only and no write access.

That is a common pattern for a script you want other people to be able to run. But not edit.

#### **Interviewer:**

Can chmod work on a whole directory recursively?

#### **Himanshu:**

Yes. Add the -R flag.

Chmod -R 755 folder applies that permission to everything inside and including all subfolders and files.

#### **Interviewer:**

Is there any risk in applying the same permission recursively like that?

#### **Himanshu:**

Yes. And a real risk.

Files and directories usually need different permissions.

Directories need the execute bit just to be entered at all. This is a different meaning of execute than it has for a regular file.

Blindly applying the same number recursively can leave directories with the wrong permission or leave files overly permissive when they should not be executable at all.

A safer approach is often to use find with separate rules for files versus directories and rather than one blanket recursive chmod.

#### **Interviewer:**

Have you seen a real problem caused by a bad recursive chmod?

#### **Himanshu:**

Yes. More than once.

A common mistake is running chmod -R 777 on a whole directory to fix a permission issue quickly.

That fixes the immediate problem. But now everything in that tree is world writable.

On a shared server and that can turn into a real security issue. Since any user on the box can now modify those files.

The better fix is almost always to find the actual specific file or directory with the wrong permission and correct just that one and rather than opening everything up.
