# What is the difference between runlevels and systemd targets

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-runlevels-and-systemd-targets

#### **Interviewer:**

How do systemd targets relate to the old runlevels?

#### **Himanshu:**

They are basically the same underlying idea and just renamed.

Runlevel 3 used to mean multi user mode with networking. But no graphical interface.

That is roughly equivalent to multi-user.target today.

#### **Interviewer:**

Are targets more flexible than runlevels were?

#### **Himanshu:**

Yes. Definitely.

You can define your own custom targets.

They also understand real dependencies between services and rather than just being a fixed number in a rigid sequence like runlevels were.

#### **Interviewer:**

Why did the industry move away from the old numbered runlevel system in the first place?

#### **Himanshu:**

Runlevels were pretty rigid.

A number alone does not really express any real relationship between services and it is just a fixed bucket that services get assigned into.

Targets express actual dependencies and this needs that to be running first. This gives systemd the information it needs to start things in parallel safely and rather than always going strictly in a fixed sequential order.

#### **Interviewer:**

If someone with an old Unix background used runlevel commands like init 3 on a modern systemd system and would that still work?

#### **Himanshu:**

Often it does and and for backward compatibility.

Systemd maps a lot of those old numeric runlevel commands onto roughly equivalent targets under the hood.

It is not the native way to interact with a systemd system anymore. But it is kept around specifically so old habits and old scripts do not break entirely.
