# What causes a fork bomb and how do you prevent one

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-causes-a-fork-bomb-and-how-do-you-prevent-one

#### **Interviewer:**

What causes a fork bomb and how would you prevent one?

#### **Himanshu:**

It is a process that keeps forking copies of itself and exponentially. Until the system runs out of process slots or memory entirely.

#### **Interviewer:**

How would you prevent this from happening?

#### **Himanshu:**

Process limits.

Ulimit -u caps how many processes a single user can spawn at once.

Without that cap in place and one bad script or even one accidental typo in a loop and can take down the whole box.

#### **Interviewer:**

Is a fork bomb always malicious or can it happen completely by accident?

#### **Himanshu:**

Usually accidental.

A bug in a script that recursively spawns processes without a proper base case is a classic mistake.

It is a common bug people write while learning and not necessarily someone deliberately trying to cause harm.

#### **Interviewer:**

If a fork bomb is already happening and how would you recover from it?

#### **Himanshu:**

That is the hard part.

The system is often too overloaded even to respond to normal commands at that point.

Having ulimit set beforehand is really the practical defense here.

Recovering after the fact and once things are already this bad and is much harder than simply preventing it in the first place.

#### **Interviewer:**

Would setting a process limit ever cause a legitimate application to fail unexpectedly?

#### **Himanshu:**

It can. If the limit is set too low for what that application needs and something like a system running many worker processes for example.

That is why the limit should be set thoughtfully and high enough for normal legitimate workloads on that system. But still low enough to catch a runaway process before it takes down the entire box.
