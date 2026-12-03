# What is the difference between hard and soft ulimits

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-hard-and-soft-ulimits

#### **Interviewer:**

What is the difference between a hard limit and a soft limit?

#### **Himanshu:**

The soft limit is what is enforced right now and in the current session.

A process can raise its own soft limit up to the hard limit. If it wants more headroom.

The hard limit is the actual ceiling.

A regular user cannot go past it and only root can raise the hard limit itself.

#### **Interviewer:**

Why have two separate levels instead of just one single fixed limit?

#### **Himanshu:**

Flexibility and mostly.

It lets a process ask for more resources when it needs them and without granting unlimited access by default to everyone.

The hard limit acts as a safety ceiling that the administrator controls. While the soft limit is the practical day to day working value.

#### **Interviewer:**

Can you give an example of a limit this applies to in practice?

#### **Himanshu:**

Open file descriptors is the most common one people run into.

A default soft limit might be 1024. This is far too low for a busy web server handling many concurrent connections.

You could raise that soft limit up to whatever the hard limit allows and without needing root privileges to do it and as long as the hard limit was already configured high enough by an administrator.

#### **Interviewer:**

Where would you go to change these limits permanently for a specific user or service?

#### **Himanshu:**

Etc security limits.conf for general user level settings.

For a systemd managed service specifically and you would set something like LimitNOFILE directly in the unit file instead. This takes priority for that particular service.

Both approaches exist because sometimes you want a blanket policy per user and other times you want a tighter and specific setting for just one service.
