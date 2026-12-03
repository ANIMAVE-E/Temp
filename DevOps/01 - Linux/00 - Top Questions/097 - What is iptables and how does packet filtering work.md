# What is iptables and how does packet filtering work

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-iptables-and-how-does-packet-filtering-work

#### **Interviewer:**

How does packet filtering work with iptables?

#### **Himanshu:**

Every packet passes through a set of chains and each chain contains a series of rules.

Each rule checks something and like source IP and destination port or protocol and either accepts and drops or passes the packet along to the next rule in the chain.

#### **Interviewer:**

Does the order of the rules matter?

#### **Himanshu:**

A lot and yes.

The first matching rule usually wins. So rule order really matters.

Get the order wrong and you can accidentally block traffic that should have been allowed or allow traffic that should have been blocked.

#### **Interviewer:**

What is a common ordering mistake people make when writing iptables rules?

#### **Himanshu:**

Putting a broad deny rule before a more specific allow rule.

If the deny rule matches first and the allow rule further down never gets reached at all. Since the packet has already been dropped by that point.

Rules generally need to go from most specific toward most general and not the other way around.

#### **Interviewer:**

Is iptables still considered the current standard or has something newer replaced it?

#### **Himanshu:**

Nftables is the newer successor and it is becoming the default on a lot of distributions now.

Iptables is still widely used and understood though. So it is not going away from most people's daily work anytime soon and even as nftables adoption grows.

#### **Interviewer:**

How would you check the current set of iptables rules on a running server?

#### **Himanshu:**

Iptables -L -v -n gives a full listing of the current rules and with verbose packet and byte counters and numeric output instead of trying to resolve hostnames.

Those counters are really useful too. Since they show you which rules are being hit in practice and not just what rules exist on paper.
