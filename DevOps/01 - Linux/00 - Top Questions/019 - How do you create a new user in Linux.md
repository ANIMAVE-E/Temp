# How do you create a new user in Linux

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-create-a-new-user-in-linux

#### **Interviewer:**

How would you create a new user?

#### **Himanshu:**

Useradd creates the account.

I would usually pair it with the -m flag and to also create their home directory at the same time.

Then set a password afterward with passwd.

#### **Interviewer:**

Is there any difference between useradd and adduser?

#### **Himanshu:**

Adduser is more interactive and it is a friendlier wrapper available on Debian based systems.

Useradd is the lower level command.

It works everywhere. But you have to set more flags yourself since it does not prompt you interactively.

#### **Interviewer:**

What if you also need to add the new user to a specific group?

#### **Himanshu:**

Usermod -aG groupname username and run after creating the account.

The -a flag really matters there.

Without it and you would wipe out their other existing group memberships entirely and instead of just adding this new one on top.

That is a mistake I have seen bite people more than once.

#### **Interviewer:**

How would you remove a user later if needed?

#### **Himanshu:**

Userdel and add -r if you also want their home directory removed along with the account.

Without -r and the account itself is gone. But their files stick around under home.

Whether you want that depends on the situation and sometimes you want to keep the files for a while before deleting them for good.

#### **Interviewer:**

Would you ever automate user creation instead of doing it manually like this?

#### **Himanshu:**

Yes. Almost always at any real scale.

Manually running useradd on every server does not scale past a handful of machines.

Configuration management tools handle this more reliably and ensuring the same set of users and group memberships exist consistently across an entire fleet.

It also makes it much easier to remove access everywhere at once and when someone leaves the team.
