# What is an SSH tunnel and when would you use one

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-an-ssh-tunnel-and-when-would-you-use-one

#### **Interviewer:**

What is an SSH tunnel and when do you use one?

#### **Himanshu:**

It forwards traffic through an existing SSH connection and letting you reach something that is not directly exposed to you otherwise.

#### **Interviewer:**

Can you give a real example?

#### **Himanshu:**

I use it a lot to reach an internal database that is only accessible from inside a private network.

Tunnel through a bastion host and suddenly localhost on my own laptop points at that database and as if it were running locally.

#### **Interviewer:**

Is there more than one type of SSH tunnel?

#### **Himanshu:**

Yes. Local forwarding is the common one I just described.

Remote forwarding does the opposite and exposing something on your own machine to the remote side instead.

There is also dynamic forwarding. This effectively turns your SSH connection into a SOCKS proxy for general traffic.

#### **Interviewer:**

Are SSH tunnels considered a real production solution or more of a debugging trick?

#### **Himanshu:**

Mostly a personal or debugging tool.

For actual production access patterns and you would want something more managed and like a proper VPN or a bastion setup with real audit logging built in.

SSH tunnels are great for quick individual access. But they are not really designed for team wide and auditable production access.

#### **Interviewer:**

What is a security consideration to keep in mind when using SSH tunnels regularly?

#### **Himanshu:**

A tunnel effectively extends your local network's reach into wherever it connects.

If your own laptop is compromised and an active tunnel could give an attacker a path into whatever internal system it was pointing at.

That is part of why production access usually needs more structure than a personal SSH tunnel. Even though tunnels are convenient for individual debugging work.
