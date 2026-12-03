# What is the difference between chown and chmod

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-chown-and-chmod

#### **Interviewer:**

What is the difference between chown and chmod?

#### **Himanshu:**

Chmod changes what you can do with a file and read and write or execute.

Chown changes who owns it and the user and group associated with the file.

#### **Interviewer:**

Can you change both the user and the group with chown at the same time?

#### **Himanshu:**

Yes. Chown user:group file does both in one command.

Leave one side out and it only changes that specific part.

For example chown :group file changes just the group and leaving the owner untouched.

#### **Interviewer:**

So how would you decide which one to use when something is inaccessible?

#### **Himanshu:**

If a file belongs to the wrong user and I would use chown.

If the permission bits themselves are wrong and read write execute and I would use chmod.

They solve different problems. So the command depends entirely on which one is broken.

#### **Interviewer:**

Have you run into a real situation where the ownership and not the permissions and was the actual problem?

#### **Himanshu:**

Yes. Fairly often.

A common one is a file created by root inside a directory a regular service account needs to write to.

The permissions might look fine on paper. But the service still cannot touch the file because it is owned by root and the service runs as a different user.

Chmod would not fix that at all.

The fix is chown and handing ownership over to the correct service account.
