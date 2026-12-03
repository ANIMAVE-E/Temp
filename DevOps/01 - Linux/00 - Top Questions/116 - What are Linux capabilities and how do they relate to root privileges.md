# What are Linux capabilities and how do they relate to root privileges

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-are-linux-capabilities-and-how-do-they-relate-to-root-privileges

#### **Interviewer:**

What are Linux capabilities?

#### **Himanshu:**

Traditionally root privilege was all or nothing. A process either had full root power or none of it.

Capabilities split that single all powerful root privilege into dozens of smaller independent pieces that can be granted individually.

#### **Interviewer:**

Can you give some examples of specific capabilities?

#### **Himanshu:**

- CAP_NET_BIND_SERVICE allows binding to ports below 1024 without full root
- CAP_NET_ADMIN allows configuring network interfaces and routing
- CAP_SYS_TIME allows changing the system clock
- CAP_CHOWN allows changing file ownership regardless of the current owner
- CAP_KILL allows sending signals to processes owned by other users

#### **Interviewer:**

How does this relate to running containers securely?

#### **Himanshu:**

By default container runtimes drop most capabilities and only grant a small safe subset.

Docker's default set for example deliberately excludes dangerous capabilities like CAP_SYS_ADMIN.

If a container needs one specific capability you grant just that one explicitly rather than falling back to running the whole container as privileged.

#### **Interviewer:**

Why is granting all capabilities through privileged mode specifically risky?

#### **Himanshu:**

Because it essentially undoes the entire point of capabilities in the first place going back to the old all or nothing root model.

A container running privileged that gets compromised gives the attacker the same broad access as root on the host in many respects.

#### **Interviewer:**

Have you had to grant a specific capability to a container rather than reaching for privileged mode?

#### **Himanshu:**

Yes a network monitoring container needed to create raw sockets. This normally requires elevated privilege.

Instead of running it privileged granting just CAP_NET_RAW gave it exactly what it needed and nothing more.

If that specific container were ever compromised the blast radius stayed limited to that one narrow capability.
