# What is stored in the etc directory

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-stored-in-the-etc-directory

#### **Interviewer:**

What kind of stuff lives in etc?

#### **Himanshu:**

Configuration files and mostly.

- Network settings
- User account information
- Service configuration files
- Cron job definitions
- SSH server settings

As a rule of thumb. If it configures how the system behaves and it is probably in etc.

#### **Interviewer:**

Is it generally safe to edit files in there directly?

#### **Himanshu:**

Usually yes and that is the normal way to configure most services.

I would always back up the original file first and before making any change.

A single typo in a config file can stop a service from starting at all.

It also helps to know how to restart the affected service after making the change. Since most config files are only read on startup.

#### **Interviewer:**

Does everything under etc apply system wide or can individual users have their own settings too?

#### **Himanshu:**

Etc is system wide and it applies to every user on that machine.

Per user configuration usually lives inside that user's own home directory instead.

Something like a dotfile there can override the system default just for that one user.

So there is a layered approach in practice.

System defaults live in etc and individual users can override specific pieces of that inside their own home directory.
