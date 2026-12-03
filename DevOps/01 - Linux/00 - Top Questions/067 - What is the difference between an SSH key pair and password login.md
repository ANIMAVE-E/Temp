# What is the difference between an SSH key pair and password login

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-an-ssh-key-pair-and-password-login

#### **Interviewer:**

Why is key based login generally preferred over password login for SSH?

#### **Himanshu:**

Passwords can be brute forced and guessed or leaked in a data breach elsewhere.

A private key is dramatically harder to crack.

It is also not something you are typing over the network that could potentially be intercepted.

#### **Interviewer:**

So do most production setups disable password login for SSH entirely?

#### **Himanshu:**

Yes. Most do.

Keys only and with password authentication turned off completely in the SSH server configuration.

That single change alone removes an entire category of automated brute force attacks against SSH.

#### **Interviewer:**

Is there ever a legitimate reason to keep password login enabled?

#### **Himanshu:**

Rarely and maybe during an initial setup phase and before keys have been distributed to everyone who needs access.

Even then and I would switch to keys only as soon as possible and disable passwords right after.

Leaving password login enabled longer than necessary is just unnecessary exposure.

#### **Interviewer:**

How would you disable password authentication for SSH and once keys are in place?

#### **Himanshu:**

Edit etc ssh sshd_config and set PasswordAuthentication to no.

Then restart the sshd service for that change to take effect.

It is worth testing key based access thoroughly before making that change. Since getting it wrong can lock you out entirely if keys were not set up correctly beforehand.
