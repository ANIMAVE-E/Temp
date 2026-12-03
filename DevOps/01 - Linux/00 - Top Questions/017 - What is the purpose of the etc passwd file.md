# What is the purpose of the etc passwd file

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-purpose-of-the-etc-passwd-file

#### **Interviewer:**

What is stored in etc passwd?

#### **Himanshu:**

Basic information about every user account on the system.

- Username
- User ID
- Group ID
- Home directory
- Default shell

#### **Interviewer:**

Does it store passwords. Given the name?

#### **Himanshu:**

Not anymore and no.

That is a bit of a misleading name today.

Actual password hashes moved to etc shadow a long time ago and specifically for security reasons.

#### **Interviewer:**

Can any user on the system read this file?

#### **Himanshu:**

Yes. It is world readable by design.

Programs need to look up usernames and user IDs constantly and for all sorts of normal operations.

So it has to stay accessible to everyone and not just root.

This is exactly why the sensitive part and the password hashes and was moved out into a separate file that only root can read.

#### **Interviewer:**

What would happen if this file got corrupted or accidentally deleted?

#### **Himanshu:**

That would be a serious problem.

Without it and the system cannot map usernames to user IDs correctly anymore.

Login could fail entirely and a lot of basic tools that depend on user lookups would start behaving strangely or breaking outright.

This is exactly why editing it directly by hand is discouraged.

Tools like useradd and usermod exist specifically so this file gets updated safely and consistently and instead of someone hand editing it and introducing a formatting mistake.
