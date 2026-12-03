# How would you harden an SSH server against brute force attacks

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-harden-an-ssh-server-against-brute-force-attacks

#### **Interviewer:**

How would you harden an SSH server against brute force attacks?

#### **Himanshu:**

The single biggest change is disabling password authentication entirely and requiring key based auth.

A brute force attack against a well generated SSH key is not practically feasible unlike password guessing.

#### **Interviewer:**

What other sshd_config changes would you make beyond disabling passwords?

#### **Himanshu:**

- PermitRootLogin no so root cannot log in directly over SSH at all
- A non standard port which cuts down drastically on automated scanning noise
- MaxAuthTries set low so a connection gets dropped quickly after a few failed attempts
- AllowUsers or AllowGroups restricting SSH access to only the specific accounts that need it

#### **Interviewer:**

Is changing the port really worth doing given a determined attacker can still find it?

#### **Himanshu:**

It is not a real security boundary on its own. You are right that a determined targeted attacker will still find it with a port scan.

But the practical benefit is cutting down massively on the constant background noise from automated bots scanning the default port.

#### **Interviewer:**

What would you add on top of these sshd_config changes for even stronger protection?

#### **Himanshu:**

Fail2ban or an equivalent to automatically ban IPs after a handful of failed attempts.

For sensitive systems putting SSH behind a VPN or a bastion host entirely is stronger still than any config hardening.

#### **Interviewer:**

Have you had to lock down an SSH server after seeing real attack traffic against it?

#### **Himanshu:**

Yes a fresh server we spun up started showing thousands of failed login attempts within hours of getting a public IP.

Entirely automated scanning.

Switching to key only auth disabling root login and adding fail2ban brought the successful risk down to essentially zero.
