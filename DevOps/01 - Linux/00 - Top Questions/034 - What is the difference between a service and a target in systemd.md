# What is the difference between a service and a target in systemd

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-a-service-and-a-target-in-systemd

#### **Interviewer:**

What is the difference between a service and a target in systemd?

#### **Himanshu:**

A service is one actual runnable unit.

Nginx or docker and something that is running as a process.

#### **Interviewer:**

And a target?

#### **Himanshu:**

A target is more like a grouping and a milestone in the boot process.

Multi-user.target for example means every service needed for a normal login session is already up and ready.

It is a checkpoint the system reaches and not a running process itself.

#### **Interviewer:**

So a target is never a running process on its own?

#### **Himanshu:**

Right. Exactly.

It just marks that a certain group of services has reached the state it expects.

Nothing about a target itself consumes CPU or memory. Since there is no actual process behind it.

#### **Interviewer:**

Can a service depend on a target or does it only work the other way around?

#### **Himanshu:**

Both directions happen.

A service can require a specific target to be reached before it starts.

A target's own definition typically lists which services must already be running before that target itself is considered reached.

It is a two way relationship and not a strict one way hierarchy.

#### **Interviewer:**

Can you give a concrete example of a few common targets?

#### **Himanshu:**

Sure.

- Multi-user.target and a full non graphical login environment
- Graphical.target and adds a graphical desktop on top of multi-user
- Rescue.target and a minimal single user recovery environment
- Reboot.target and used specifically to trigger a system reboot

Most servers boot directly into multi-user.target. Since they never need a graphical environment at all.
