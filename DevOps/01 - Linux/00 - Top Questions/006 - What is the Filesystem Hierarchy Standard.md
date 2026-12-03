# What is the Filesystem Hierarchy Standard

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-filesystem-hierarchy-standard

#### **Interviewer:**

What is the Filesystem Hierarchy Standard?

#### **Himanshu:**

It is basically the convention for where things live on a Linux system.

- Configuration files go in /etc
- Binaries go in /bin and /usr/bin
- Logs and variable data go in /var
- User home directories go in /home

It is a standard in the sense that most distributions agree to follow it closely.

#### **Interviewer:**

Why does that consistency matter in practice?

#### **Himanshu:**

Because tools and scripts can assume it.

If every distro put configuration files wherever it wanted and nothing would work reliably across different systems.

FHS is what makes that predictable and no matter which distro you happen to land on.

Package installers rely on this heavily too.

They know exactly where to place files without needing to ask the user.

#### **Interviewer:**

Do all distros follow it in exactly the same way?

#### **Himanshu:**

Mostly and yes and with small variations here and there.

Some distros add their own extra directories for specific tooling.

Some newer distros have started merging directories that were historically separate and like folding /bin into /usr/bin.

But the core directories are consistent enough that muscle memory carries over almost completely between distros.

#### **Interviewer:**

If you were debugging an unfamiliar system and how would this standard help you?

#### **Himanshu:**

It gives me a starting map before I even look at anything specific to that machine.

I already know configuration will likely be in etc.

I already know logs will likely be in var log.

That means I can start investigating an issue immediately and without having to first figure out the basic layout of the filesystem.

It is one of those things that seems minor until you are on a completely unfamiliar box at 2am during an incident and suddenly it saves real time.
