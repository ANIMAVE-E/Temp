# What is the purpose of bashrc versus bash profile

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-purpose-of-bashrc-versus-bash-profile

#### **Interviewer:**

So what is the actual split in purpose between bashrc and bash_profile?

#### **Himanshu:**

Bash_profile runs once and at login.

It is a good place for things meant to happen just once per session and environment variables being the classic example.

#### **Interviewer:**

And bashrc?

#### **Himanshu:**

Bashrc runs every single time you open a new interactive shell and even without logging in again.

Aliases and shell functions usually belong there instead. Since you want those available in every new shell and not just the first one.

#### **Interviewer:**

What is a common way people bridge the two together?

#### **Himanshu:**

A lot of setups have bash_profile simply source bashrc.

That way and everything effectively lands in one place and you avoid duplicating the same settings across both files.

It also means you only have to remember to edit one file for most day to day customizations.

#### **Interviewer:**

What would happen if you put a heavy and slow command inside bashrc by mistake?

#### **Himanshu:**

Every single new interactive shell you open would slow down. Since bashrc runs on each one.

That is a real annoyance if the slow command is something like a network call or a heavy script. Since it adds delay every time you open a new terminal and not just once per login.

That is exactly why heavier and one time setup work belongs in bash_profile instead and not in bashrc.
