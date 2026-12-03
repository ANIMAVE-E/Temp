# How do numeric file permissions like 755 work

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-numeric-file-permissions-like-755-work

#### **Interviewer:**

How does a number like 755 work for file permissions?

#### **Himanshu:**

Each digit is a sum of values.

- Read is worth 4
- Write is worth 2
- Execute is worth 1

So a 7 means read plus write plus execute and all three added together.

#### **Interviewer:**

How would you break down 755 specifically?

#### **Himanshu:**

755 gives the owner a 7 and full access and read write and execute.

Group gets a 5 and read and execute. But no write.

Others also get a 5 and the same as group.

The same pattern applies every time and you just add up whichever permissions you want at each of the three positions.

#### **Interviewer:**

What would 644 mean then and using that same logic?

#### **Himanshu:**

Owner gets read and write. But no execute and that is a 6.

Group and others get read only and a 4 each.

That is a pretty common default for regular files that are not meant to be run as scripts.

#### **Interviewer:**

What about something like 700? When would you use that?

#### **Himanshu:**

That means the owner gets full access and group and others get nothing at all.

You would use that for something sensitive.

A private SSH key file is the classic example.

SSH will refuse to use a private key if its permissions are too open and exactly to force this kind of restriction.

#### **Interviewer:**

Is there a way to see permissions without doing the math in your head every time?

#### **Himanshu:**

Yes. Ls -l shows the letter form too.

Something like rwxr-xr-x. This is the same as 755 just spelled out in letters instead of numbers.

Some people find the letter form easier to read at a glance. Since you can directly see which of the three groups has which permission and without doing any arithmetic.
